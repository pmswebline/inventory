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
CloseApplications=force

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

[InstallDelete]
; Delete the old state files every time the installer runs
Type: files; Name: "{app}\sync_status.json"
Type: files; Name: "{app}\client.json"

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

; Open Port 3000 in Windows Firewall (Silently)
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""Inventory API Port 3000"" dir=in action=allow protocol=TCP localport=3000"; Flags: runhidden; StatusMsg: "Configuring Windows Firewall..."

[UninstallRun]
; Remove the Port 3000 rule from Windows Firewall when the app is uninstalled
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Inventory API Port 3000"""; Flags: runhidden

[Code]
// 1. Implementation of NeedsVC (Checks if VC++ Redist is already installed)
function NeedsVC: Boolean;
var
  VCRuntimeInstalled: Cardinal;
begin
  // Check registry for Visual C++ 2015-2022 Redistributable (x64)
  // If it's NOT found, we return True (meaning we DO need to install it)
  if RegQueryDWordValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', VCRuntimeInstalled) then
  begin
    Result := (VCRuntimeInstalled <> 1);
  end
  else
  begin
    Result := True;
  end;
end;

// 2. Implementation of PrepareToInstall (Kills the apps before overwriting files)
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  // Forcefully kill the Flutter UI so it stops locking the files
  // /F = Force, /IM = Image Name, /T = Kill child processes
  //Exec('taskkill.exe', '/F /IM inventory.exe /T', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  
  // Forcefully kill the Node.js backend
  Exec('taskkill.exe', '/F /IM server.exe /T', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
 
  // Give Windows a small breath (1 second) to release file locks
  Sleep(1000);

  Result := '';
end;