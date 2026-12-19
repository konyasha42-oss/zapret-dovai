#define AppName "Zapret Installer by dovai"
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{A8D2F7D1-2B9C-4D1C-9C2E-8F7A8C1D2026}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=dovai
DefaultDirName=C:\Zapret
DefaultGroupName=Zapret
DisableProgramGroupPage=yes
Uninstallable=no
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

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Run]
Filename: "{app}\Обход меню.bat"; Description: "Запустить меню Zapret"; Flags: postinstall nowait skipifsilent; Tasks: launchmenu
