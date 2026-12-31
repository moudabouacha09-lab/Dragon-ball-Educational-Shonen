; Inno Setup Script for Ki-Script: Hero Worlds
; Build with Inno Setup 6 (ISCC.exe tools\KiScript-Setup.iss)
; Or run: powershell -ExecutionPolicy Bypass -File tools\build_installer.ps1

#define MyAppName "Ki-Script: Hero Worlds"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Ki-Script"
#define MyAppExeName "KiScript.exe"

[Setup]
AppId={{8F4C2E91-3B7A-4D1E-9C5F-2A6B8E0D4F7A}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\KiScript
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\build
OutputBaseFilename=KiScript-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\build\KiScript.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\PARENT_GUIDE.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autoprograms}\Parent Guide"; Filename: "{app}\PARENT_GUIDE.md"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
