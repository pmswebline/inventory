[Setup]
AppName=Inventory
AppVersion=1.1.31
AppPublisher=Webline Infosoft Pvt. Ltd.
DefaultDirName={sd}\Inventory
DefaultGroupName=Inventory
OutputBaseFilename=Inventory_Installer
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin

[Files]
; Main application binaries
Source: "D:\inventory\pms_backend\server.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\pms_backend\license.key"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\pms_backend\sysConfig.enc"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\pms_backend\run_hidden.vbs"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "D:\inventory\windows\runner\resources\play_store_512.ico"; DestDir: "{app}\resources"; Flags: ignoreversion

; Redistributables and backend setup
Source: "D:\inventory\installer\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\play_store_512.ico"
Name: "{commondesktop}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\play_store_512.ico"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional icons:"

[Registry]
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "InventoryBackendServer"; ValueData: "wscript.exe ""{app}\run_hidden.vbs"""; Flags: uninsdeletevalue

[Run]
; 1. Install VC++ First
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ Redistributable..."; Check: NeedsVC

; 2. Start the Node.js Backend (Silently via VBScript - No arguments needed now)
Filename: "wscript.exe"; Parameters: """{app}\run_hidden.vbs"""; Flags: nowait

; 3. Start the Flutter UI (Visible to the user)
Filename: "{app}\inventory.exe"; Description: "Launch Inventory POS"; Flags: nowait postinstall skipifsilent

[Code]
function NeedsVC: Boolean;
begin
  Result := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  if CurStep = ssInstall then
  begin
    // 1. Forcefully and silently kill the Flutter UI
    Exec('taskkill.exe', '/F /IM inventory.exe /T', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    
    // 2. Forcefully and silently kill the Node.js backend
    Exec('taskkill.exe', '/F /IM server.exe /T', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;
