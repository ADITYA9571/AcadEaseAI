#define MyAppName "AcadEaseAI"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "AcadEaseAI"
#define MyAppExeName "AcadEaseAI.exe"

[Setup]
AppId={{8C47B8C3-9E26-4D37-9B2B-ADAC4C6F8210}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\AcadEaseAI
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=installer_output
OutputBaseFilename=AcadEaseAI Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "application\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\AcadEaseAI"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\AcadEaseAI"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch AcadEaseAI"; Flags: postinstall nowait skipifsilent
