[Setup]
AppName=Inventory
AppVersion=1.1.31
AppPublisher=Webline Infosoft Pvt. Ltd.
DefaultDirName={pf}\Inventory
DefaultGroupName=Inventory
OutputBaseFilename=Inventory_Installer
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin

[Files]
; Main application binaries
Source: "D:\inventory\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "D:\inventory\windows\runner\resources\play_store_512.ico"; DestDir: "{app}\resources"; Flags: ignoreversion

; Redistributables and backend setup
Source: "D:\inventory\installer\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
//Source: "D:\pms_plus\installer\postgresql-17.5-3-windows-x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
//Source: "D:\pms_plus\installer\node-v22.17.1-x64.msi"; DestDir: "{tmp}"; Flags: deleteafterinstall
//Source: "D:\pms_plus\installer\tables.sql"; DestDir: "{tmp}"; Flags: deleteafterinstall
//Source: "D:\pms_plus\installer\install_backend.bat"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\play_store_512.ico"
Name: "{commondesktop}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\play_store_512.ico"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional icons:"

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ Redistributable..."; Check: NeedsVC
//Filename: "{tmp}\install_backend.bat"; Flags: runhidden
Filename: "{app}\inventory.exe"; Description: "Launch inventory"; Flags: nowait postinstall skipifsilent

[Code]
function NeedsVC: Boolean;
begin
  Result := True;
end;
