#define AppName "Zapret Installer by dovai"
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{A8D2F7D1-2B9C-4D1C-9C2E-8F7A8C1D2026}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=dovai
SetupIconFile={#SourceDir}\1.ico
DefaultDirName=C:\Zapret
DefaultGroupName=Zapret
DisableProgramGroupPage=yes
Uninstallable=yes
UninstallDisplayName=Zapret by dovai
UninstallDisplayIcon={uninstallexe}
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64
WizardStyle=modern
OutputDir=..\dist
OutputBaseFilename=Zapret_Installer_VER_{#AppVersion}
Compression=lzma2/ultra64
SolidCompression=yes

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "launchmenu"; Description: "Запустить меню Zapret после распаковки"; Flags: unchecked
Name: "desktopicon"; Description: "Создать ярлык Zapret на рабочем столе"; GroupDescription: "Дополнительные параметры:"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\Zapret"; Filename: "{app}\Обход меню.bat"; WorkingDir: "{app}"; IconFilename: "{app}\1.ico"; Tasks: desktopicon

[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -Command \"$ErrorActionPreference='SilentlyContinue'; Stop-Service -Name zapret -Force; sc.exe delete zapret | Out-Null; Get-Process winws2 -ErrorAction SilentlyContinue | Stop-Process -Force\""; Flags: runhidden waituntilterminated

[UninstallDelete]
Type: filesandordirs; Name: "{app}"

[Run]
Filename: "{app}\Обход меню.bat"; Description: "Запустить меню Zapret"; Flags: postinstall nowait skipifsilent; Tasks: launchmenu
