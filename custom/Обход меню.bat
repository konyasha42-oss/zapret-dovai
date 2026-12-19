@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

set "APP_VERSION=unknown"
if exist "%~dp0version.txt" set /p "APP_VERSION="<"%~dp0version.txt"

rem Проверяем обновления только в собственном репозитории dovai.
set "LATEST_VERSION="
for /f "usebackq delims=" %%V in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $r = Invoke-RestMethod -Uri 'https://api.github.com/repos/konyasha42-oss/zapret-dovai/releases/latest' -TimeoutSec 3 -Headers @{'User-Agent'='dovai-zapret-menu'}; if ($r.tag_name -match '^flowseal-(.+)
:main_menu
cls
echo =====================================================================
echo      ГЛАВНОЕ МЕНЮ ЗАПУСКА ПРОГРАММ "ZAPRET" ОТ dovai (VER !APP_VERSION!)
echo =====================================================================
echo.
echo Выберите режим запуска:
echo.
echo  [1] — Временный режим (выбор конкретной конфигурации)
echo  [2] — Постоянный режим
echo  [0] — Выход из программы
echo.
choice /c 120 /n /m "Ваш выбор (нажмите клавишу): "

if errorlevel 3 exit /b
if errorlevel 2 goto launch_permanent
if errorlevel 1 goto temp_menu
goto main_menu

:temp_menu
cls
echo =====================================================================
echo             ВРЕМЕННЫЙ РЕЖИМ — ВЫБОР КОНФИГУРАЦИИ
echo =====================================================================
echo.
echo Выберите конфигурацию (нажмите цифру и Enter):
echo.

set "config_count=0"
for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%~dp0' -Filter 'general*.bat' -File | Sort-Object @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {0} else {1}}}, @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {if ($matches[1] -eq '') {1} else {[int]$matches[1]}} else {0}}}, Name | ForEach-Object {$_.Name}"') do (
    set /a config_count+=1
    echo  [!config_count!] — %%~nF
)

if "!config_count!"=="0" (
    echo ❌ Файлы general*.bat не найдены!
    echo.
    pause
    goto main_menu
)

echo.
echo  [0] — Назад в главное меню
echo  [00] — Выход из программы
echo.
set "selection="
set /p "selection=Введите номер конфигурации и подтвердите Enter: "

if "!selection!"=="00" exit /b
if "!selection!"=="0" goto main_menu

set "invalid="
if not defined selection set "invalid=1"
for /f "delims=0123456789" %%A in ("!selection!") do set "invalid=1"
if defined invalid goto invalid_choice

set "selected_file="
set "config_count=0"
for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%~dp0' -Filter 'general*.bat' -File | Sort-Object @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {0} else {1}}}, @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {if ($matches[1] -eq '') {1} else {[int]$matches[1]}} else {0}}}, Name | ForEach-Object {$_.Name}"') do (
    set /a config_count+=1
    if "!config_count!"=="!selection!" set "selected_file=%%F"
)

if not defined selected_file goto invalid_choice

echo.
echo Запуск: !selected_file!
call "%~dp0!selected_file!"
exit /b

:invalid_choice
echo.
echo ❌ Неверный выбор! Нажмите любую клавишу для продолжения...
pause >nul
goto temp_menu

:launch_permanent
cls
echo Запуск Постоянного режима...
echo.
if not exist "%~dp0service.bat" (
    echo ❌ Файл service.bat не найден!
    pause
    goto main_menu
)
call "%~dp0service.bat"
echo.
echo Постоянный режим завершён. Нажмите любую клавишу для возврата...
pause >nul
goto main_menu
) { $Matches[1] } } catch { }"`) do set "LATEST_VERSION=%%V"

if defined LATEST_VERSION if /i not "!LATEST_VERSION!"=="!APP_VERSION!" (
    echo.
    echo =====================================================================
    echo  ДОСТУПНО ОБНОВЛЕНИЕ ZAPRET!
    echo  Установлена версия: !APP_VERSION!
    echo  Новая версия:       !LATEST_VERSION!
    echo  Скачать: https://github.com/konyasha42-oss/zapret-dovai/releases/latest
    echo =====================================================================
    echo.
    timeout /t 5 >nul
)

:main_menu
cls
echo =====================================================================
echo      ГЛАВНОЕ МЕНЮ ЗАПУСКА ПРОГРАММ "ZAPRET" ОТ dovai (VER !APP_VERSION!)
echo =====================================================================
echo.
echo Выберите режим запуска:
echo.
echo  [1] — Временный режим (выбор конкретной конфигурации)
echo  [2] — Постоянный режим
echo  [0] — Выход из программы
echo.
choice /c 120 /n /m "Ваш выбор (нажмите клавишу): "

if errorlevel 3 exit /b
if errorlevel 2 goto launch_permanent
if errorlevel 1 goto temp_menu
goto main_menu

:temp_menu
cls
echo =====================================================================
echo             ВРЕМЕННЫЙ РЕЖИМ — ВЫБОР КОНФИГУРАЦИИ
echo =====================================================================
echo.
echo Выберите конфигурацию (нажмите цифру и Enter):
echo.

set "config_count=0"
for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%~dp0' -Filter 'general*.bat' -File | Sort-Object @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {0} else {1}}}, @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {if ($matches[1] -eq '') {1} else {[int]$matches[1]}} else {0}}}, Name | ForEach-Object {$_.Name}"') do (
    set /a config_count+=1
    echo  [!config_count!] — %%~nF
)

if "!config_count!"=="0" (
    echo ❌ Файлы general*.bat не найдены!
    echo.
    pause
    goto main_menu
)

echo.
echo  [0] — Назад в главное меню
echo  [00] — Выход из программы
echo.
set "selection="
set /p "selection=Введите номер конфигурации и подтвердите Enter: "

if "!selection!"=="00" exit /b
if "!selection!"=="0" goto main_menu

set "invalid="
if not defined selection set "invalid=1"
for /f "delims=0123456789" %%A in ("!selection!") do set "invalid=1"
if defined invalid goto invalid_choice

set "selected_file="
set "config_count=0"
for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%~dp0' -Filter 'general*.bat' -File | Sort-Object @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {0} else {1}}}, @{Expression={if ($_.BaseName -match '\(ALT(\d*)\)') {if ($matches[1] -eq '') {1} else {[int]$matches[1]}} else {0}}}, Name | ForEach-Object {$_.Name}"') do (
    set /a config_count+=1
    if "!config_count!"=="!selection!" set "selected_file=%%F"
)

if not defined selected_file goto invalid_choice

echo.
echo Запуск: !selected_file!
call "%~dp0!selected_file!"
exit /b

:invalid_choice
echo.
echo ❌ Неверный выбор! Нажмите любую клавишу для продолжения...
pause >nul
goto temp_menu

:launch_permanent
cls
echo Запуск Постоянного режима...
echo.
if not exist "%~dp0service.bat" (
    echo ❌ Файл service.bat не найден!
    pause
    goto main_menu
)
call "%~dp0service.bat"
echo.
echo Постоянный режим завершён. Нажмите любую клавишу для возврата...
pause >nul
goto main_menu
