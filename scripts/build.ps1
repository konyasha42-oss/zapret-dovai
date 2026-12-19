$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$repo = "Flowseal/zapret-discord-youtube"
$api = "https://api.github.com/repos/$repo/releases/latest"
$headers = @{
    "Accept" = "application/vnd.github+json"
    "User-Agent" = "dovai-zapret-auto-builder"
}

Write-Host "Получаю метаданные последнего стабильного релиза Flowseal..."
$release = Invoke-RestMethod -Uri $api -Headers $headers
$version = [string]$release.tag_name
if ([string]::IsNullOrWhiteSpace($version)) { throw "GitHub API не вернул tag_name." }
if ($release.draft -or $release.prerelease) { throw "Последний релиз оказался draft/prerelease; сборка остановлена." }

$asset = $release.assets | Where-Object {
    $_.name -eq "zapret-discord-youtube-$version.zip"
} | Select-Object -First 1
if (-not $asset) {
    throw "В релизе $version не найден ожидаемый ZIP: zapret-discord-youtube-$version.zip"
}

$work = Join-Path $env:RUNNER_TEMP "zapret-build"
$download = Join-Path $work "upstream.zip"
$expanded = Join-Path $work "expanded"
$source = Join-Path $work "source"
$upstreamRepoDir = Join-Path $env:GITHUB_WORKSPACE "upstream"

Remove-Item $upstreamRepoDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $upstreamRepoDir -Force | Out-Null
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $expanded, $source -Force | Out-Null

Write-Host "Скачиваю $($asset.name)..."
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $download -Headers $headers
$actualHash = (Get-FileHash -LiteralPath $download -Algorithm SHA256).Hash.ToLowerInvariant()
$expectedHash = ([string]$asset.digest -replace '^sha256:', '').ToLowerInvariant()
if ($expectedHash -and $actualHash -ne $expectedHash) {
    throw "SHA-256 не совпадает. Ожидался $expectedHash, получен $actualHash."
}

Expand-Archive -LiteralPath $download -DestinationPath $expanded -Force

# Ищем корень ZIP, где находятся service.bat, general.bat и ожидаемые каталоги.
$candidates = Get-ChildItem -LiteralPath $expanded -Filter "service.bat" -File -Recurse |
    Where-Object {
        $root = $_.Directory.FullName
        (Test-Path (Join-Path $root "general.bat")) -and
        (Test-Path (Join-Path $root "bin")) -and
        (Test-Path (Join-Path $root "lua")) -and
        (Test-Path (Join-Path $root "lists")) -and
        (Test-Path (Join-Path $root "utils"))
    }

$upstreamRoot = $candidates | Select-Object -First 1 | ForEach-Object { $_.Directory.FullName }
if (-not $upstreamRoot) {
    throw "Не удалось определить корень официального архива: отсутствуют service.bat/general.bat или ожидаемые каталоги."
}

Write-Host "Копирую официальный комплект из $upstreamRoot"
Get-ChildItem -LiteralPath $upstreamRoot -Force | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $source -Recurse -Force
    Copy-Item -LiteralPath $_.FullName -Destination $upstreamRepoDir -Recurse -Force
}

# Сохраняем пользовательский BAT. Версия берётся из официального Release tag.
$customMenu = Join-Path $env:GITHUB_WORKSPACE "custom\Обход меню.bat"
if (-not (Test-Path -LiteralPath $customMenu)) { throw "В репозитории отсутствует custom\Обход меню.bat." }
Copy-Item -LiteralPath $customMenu -Destination (Join-Path $source "Обход меню.bat") -Force
Set-Content -LiteralPath (Join-Path $source "version.txt") -Value $version -Encoding UTF8

# Проверки комплектности — не публикуем сборку при изменении структуры upstream.
$required = @("service.bat", "general.bat", "Обход меню.bat", "bin", "lua", "lists", "utils")
foreach ($item in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $source $item))) {
        throw "После подготовки отсутствует обязательный компонент: $item"
    }
}
$configs = @(Get-ChildItem -LiteralPath $source -Filter "general*.bat" -File)
if ($configs.Count -lt 1) { throw "Не найден ни один general*.bat." }

# Добавляем сценарий полной очистки служб и процессов при деинсталляции.
$cleanupScript = Join-Path $env:GITHUB_WORKSPACE "custom\uninstall-cleanup.ps1"
if (-not (Test-Path -LiteralPath $cleanupScript)) { throw "Не найден custom\uninstall-cleanup.ps1." }
Copy-Item -LiteralPath $cleanupScript -Destination (Join-Path $source "uninstall-cleanup.ps1") -Force

# Дополнительные пользовательские файлы (например, иконка) можно держать в custom.
# Пересобираем ICO с несколькими размерами: так Windows корректно отображает
# значок в списке установленных приложений, свойствах и ярлыках.
$customIcon = Join-Path $env:GITHUB_WORKSPACE "custom\1.ico"
if (Test-Path -LiteralPath $customIcon) {
    Add-Type -AssemblyName System.Drawing
    $icon = [System.Drawing.Icon]::new($customIcon, 256, 256)
    $baseBitmap = $icon.ToBitmap()
    $sizes = @(16, 24, 32, 48, 64, 128, 256)
    $entries = @()

    foreach ($size in $sizes) {
        # Классический ICO DIB (BMP), а не PNG внутри ICO:
        # некоторые окна Windows некорректно извлекают PNG-кадры из значков.
        $bitmap = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.DrawImage($baseBitmap, 0, 0, $size, $size)
        $graphics.Dispose()

        $imageStream = [System.IO.MemoryStream]::new()
        $imageWriter = [System.IO.BinaryWriter]::new($imageStream)
        $imageWriter.Write([UInt32]40)                 # BITMAPINFOHEADER
        $imageWriter.Write([Int32]$size)
        $imageWriter.Write([Int32]($size * 2))         # XOR + AND masks
        $imageWriter.Write([UInt16]1)
        $imageWriter.Write([UInt16]32)
        $imageWriter.Write([UInt32]0)                  # BI_RGB
        $imageWriter.Write([UInt32]($size * $size * 4))
        $imageWriter.Write([Int32]0)
        $imageWriter.Write([Int32]0)
        $imageWriter.Write([UInt32]0)
        $imageWriter.Write([UInt32]0)

        # 32-bit BGRA pixels, bottom-up as required by ICO DIB.
        for ($y = $size - 1; $y -ge 0; $y--) {
            for ($x = 0; $x -lt $size; $x++) {
                $pixel = $bitmap.GetPixel($x, $y)
                $imageWriter.Write([byte]$pixel.B)
                $imageWriter.Write([byte]$pixel.G)
                $imageWriter.Write([byte]$pixel.R)
                $imageWriter.Write([byte]$pixel.A)
            }
        }

        # 1-bit AND mask, padded to 32-bit rows; all pixels opaque to mask.
        $maskStride = [int]([Math]::Ceiling($size / 32.0) * 4)
        $mask = New-Object byte[] ($maskStride * $size)
        $imageWriter.Write([byte[]]$mask)
        $imageWriter.Flush()
        $entries += ,@{ Size = $size; Bytes = $imageStream.ToArray() }
        $imageWriter.Dispose()
        $imageStream.Dispose()
        $bitmap.Dispose()
    }

    $icoPath = Join-Path $source "1.ico"
    $file = [System.IO.File]::Create($icoPath)
    $writer = New-Object System.IO.BinaryWriter($file)
    $writer.Write([UInt16]0)
    $writer.Write([UInt16]1)
    $writer.Write([UInt16]$entries.Count)

    $offset = 6 + (16 * $entries.Count)
    foreach ($entry in $entries) {
        $dimension = if ($entry.Size -eq 256) { [byte]0 } else { [byte]$entry.Size }
        $writer.Write($dimension)
        $writer.Write($dimension)
        $writer.Write([byte]0)
        $writer.Write([byte]0)
        $writer.Write([UInt16]1)
        $writer.Write([UInt16]32)
        $writer.Write([UInt32]$entry.Bytes.Length)
        $writer.Write([UInt32]$offset)
        $offset += $entry.Bytes.Length
    }
    foreach ($entry in $entries) { $writer.Write([byte[]]$entry.Bytes) }

    $writer.Dispose()
    $file.Dispose()
    $baseBitmap.Dispose()
    $icon.Dispose()
    Write-Host "Создан многоразмерный 1.ico: $($sizes -join ', ') px."
}

# Создаём безвредный EXE-контейнер с ресурсом иконки для Windows Apps.
# Он нужен только как источник значка и не выполняет никаких действий.
$iconHostSource = Join-Path $work "iconhost.cs"
$iconHostExe = Join-Path $source "zapret-icon.exe"
Set-Content -LiteralPath $iconHostSource -Value 'internal static class IconHost { private static void Main() { } }' -Encoding ASCII
$csc = Join-Path $env:WINDIR "Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path -LiteralPath $csc)) {
    $csc = Join-Path $env:WINDIR "Microsoft.NET\Framework\v4.0.30319\csc.exe"
}
if (-not (Test-Path -LiteralPath $csc)) { throw "Не найден C# compiler для создания iconhost EXE." }
& $csc /nologo /target:winexe "/win32icon:$((Join-Path $source '1.ico'))" "/out:$iconHostExe" $iconHostSource
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $iconHostExe)) {
    throw "Не удалось создать EXE-источник иконки."
}
Write-Host "Создан zapret-icon.exe для отображения значка в Windows Apps."

"ZAPRET_VERSION=$version" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
"BUILD_SOURCE_DIR=$source" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
"BUILD_OUTPUT_DIR=$env:GITHUB_WORKSPACE\dist" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
Write-Host "Подготовлена версия $version. Найдено конфигураций: $($configs.Count)"
