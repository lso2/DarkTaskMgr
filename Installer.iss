; DarkTaskMgr one-click installer for Inno Setup (https://jrsoftware.org/isinfo.php).
;
; Produces DarkTaskMgrSetup.exe. DarkTaskMgr is a user-mode app that writes only HKCU and
; %APPDATA%, so the installer runs without administrator rights (PrivilegesRequired=lowest). It
; installs the executable, creates a Start Menu entry and an optional Desktop shortcut so it
; launches like any app, and starts it. Uninstall stops the app and removes the shortcuts.
;
; To build: open DarkTaskMgr.sln in Visual Studio and build (Release|x64 preferred, Debug|x64 also
; works) so DarkTaskMgr.exe exists, then open this file in Inno Setup and press Compile.

#define MyAppName "DarkTaskMgr"
#define MyAppVersion "1.1.1"
#define MyAppPublisher "PlexPixel"
#define MyAppExe "DarkTaskMgr.exe"

#if FileExists(AddBackslash(SourcePath) + "DarkTaskMgr\bin\x64\Release\" + MyAppExe)
  #define Config "Release"
#elif FileExists(AddBackslash(SourcePath) + "DarkTaskMgr\bin\x64\Debug\" + MyAppExe)
  #define Config "Debug"
#else
  #define Config "Release"
#endif

[Setup]
AppId={{D9F3B1A0-6C2E-4B7D-9E10-3A5C7F2D4B60}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\{#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
OutputBaseFilename=DarkTaskMgrSetup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Setup continues only after the license is accepted.
LicenseFile=LICENSE
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
CloseApplications=yes
RestartApplications=no
SetupIconFile=DarkTaskMgr\darktaskmgr.ico

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"
Name: "deskmenu"; Description: "Add 'Dark Task Manager' to the desktop right-click menu"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "DarkTaskMgr\bin\x64\{#Config}\{#MyAppExe}"; DestDir: "{app}"; Flags: ignoreversion
; The license is installed with the program.
Source: "LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"
Name: "{userdesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Tasks: desktopicon

[Registry]
; Windows does not allow adding items to the taskbar's right-click menu, so this adds a right-click
; entry to the desktop background instead (per-user, no admin, removed on uninstall).
Root: HKCU; Subkey: "Software\Classes\DirectoryBackground\shell\DarkTaskMgr"; ValueType: string; ValueData: "Dark Task Manager"; Flags: uninsdeletekey; Tasks: deskmenu
Root: HKCU; Subkey: "Software\Classes\DirectoryBackground\shell\DarkTaskMgr"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExe},0"; Tasks: deskmenu
Root: HKCU; Subkey: "Software\Classes\DirectoryBackground\shell\DarkTaskMgr\command"; ValueType: string; ValueData: """{app}\{#MyAppExe}"""; Tasks: deskmenu

[Run]
Filename: "{app}\{#MyAppExe}"; Description: "Launch DarkTaskMgr"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{cmd}"; Parameters: "/c taskkill /im {#MyAppExe} /f"; Flags: runhidden; RunOnceId: "StopDarkTaskMgr"

[Code]
// The license page opens with nothing agreed to, on a first install and on an upgrade.
procedure InitializeWizard;
begin
  WizardForm.LicenseNotAcceptedRadio.Checked := True;
end;
