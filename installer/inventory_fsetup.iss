[Setup]
AppName=Inventory
AppVersion=1.1.31
AppPublisher=Webline
DefaultDirName={sd}\Inventory
DefaultGroupName=Inventory
OutputBaseFilename=Inventory_Installer
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin 
CloseApplications=no
RestartApplications=no

[Types]
Name: "server"; Description: "Main Server (Database & User Interface)"
Name: "client"; Description: "Network Terminal (User Interface Only)"

[Components]
Name: "ui"; Description: "Inventory POS Interface"; Types: server client; Flags: fixed
Name: "backend"; Description: "Local Backend Server Services"; Types: server

[Files]
; UI Files (Installed on both Server and Client)
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Components: ui
Source: "..\windows\runner\resources\app_icon.ico"; DestDir: "{app}\resources"; Flags: ignoreversion; Components: ui
Source: "vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

; Backend Files (Installed ONLY on the Server) - renamed to inventory_server.exe to avoid collision with any other server.exe
Source: "..\pms_backend\inventory_server.exe"; DestDir: "{app}"; DestName: "inventory_server.exe"; Flags: ignoreversion; Components: backend
Source: "..\pms_backend\license.key"; DestDir: "{app}"; Flags: ignoreversion; Components: backend
Source: "..\pms_backend\sysConfig.enc"; DestDir: "{app}"; Flags: ignoreversion; Components: backend
Source: "..\pms_backend\run_hidden.vbs"; DestDir: "{app}"; Flags: ignoreversion; Components: backend

[InstallDelete]
Type: files; Name: "{app}\sync_status.json"
Type: files; Name: "{app}\client.json"

[Icons]
Name: "{group}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\app_icon.ico"
Name: "{commondesktop}\inventory"; Filename: "{app}\inventory.exe"; IconFilename: "{app}\resources\app_icon.ico"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional icons:"

[Run]
; VC++ Redist is required for both Flutter Windows apps and Node.js
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; Check: NeedsVC

; Firewall rule (allow ports 3000-3020 for backend API)
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""Inventory API"" dir=in action=allow protocol=TCP localport=3000-3020"; Flags: runhidden; Components: backend

; Create Scheduled Task to run Server on Startup with Highest Privileges (ONLY on the Server)
Filename: "{sys}\schtasks.exe"; Parameters: "/Create /F /TN ""InventoryBackendServer"" /TR ""wscript.exe \""{app}\run_hidden.vbs\"""" /SC ONSTART /RL HIGHEST /RU SYSTEM"; Flags: runhidden; Components: backend

; Start the Server immediately after installation without waiting for a reboot
Filename: "wscript.exe"; Parameters: """{app}\run_hidden.vbs"""; WorkingDir: "{app}"; Flags: nowait; Components: backend

; Launch Flutter UI (On both)
Filename: "{app}\inventory.exe"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Remove Firewall rule (ONLY if it was a Server)
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Inventory API"""; Flags: runhidden; Components: backend

; Remove Scheduled Task
Filename: "{sys}\schtasks.exe"; Parameters: "/Delete /TN ""InventoryBackendServer"" /F"; Flags: runhidden; Components: backend

[Code]
function NeedsVC: Boolean;
var
  VCRuntimeInstalled: Cardinal;
begin
  if RegQueryDWordValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', VCRuntimeInstalled) then
  begin
    Result := (VCRuntimeInstalled <> 1);
  end
  else
  begin
    Result := True;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Exec('taskkill.exe', '/F /IM inventory.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec('taskkill.exe', '/F /IM inventory_server.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(1000);
  Result := '';
end;

procedure UpdateLocalServerConfig;
var
  ConfigPath: String;
  ServerPortPath: String;
  ConfigText: AnsiString;
  PortText: AnsiString;
  LowerText: String;
  BaseUrlKey: String;
  DefaultBaseUrl: String;
  KeyPos: Integer;
  ColonPos: Integer;
  ValueStart: Integer;
  ValueEnd: Integer;
  InsertPos: Integer;
  I: Integer;
  Prefix: String;
  SaveOk: Boolean;
  PortValue: Integer;
begin
  { Client-only installations must keep their configured remote server URL. }
  if not WizardIsComponentSelected('backend') then
    exit;

  ConfigPath := ExpandConstant('{app}\server_config.json');
  DefaultBaseUrl := 'http://127.0.0.1:3000';
  ServerPortPath := ExpandConstant('{app}\server_port.txt');
  if FileExists(ServerPortPath) and LoadStringFromFile(ServerPortPath, PortText) then
  begin
    PortValue := StrToIntDef(Trim(PortText), 0);
    if (PortValue >= 1) and (PortValue <= 65535) then
      DefaultBaseUrl := 'http://127.0.0.1:' + IntToStr(PortValue);
  end;
  BaseUrlKey := '"baseUrl"';

  if not FileExists(ConfigPath) then
  begin
    SaveOk := SaveStringToFile(ConfigPath,
      '{"baseUrl":"' + DefaultBaseUrl + '","outlets":[]}' + #13#10, False);
    if not SaveOk then
      Log('Could not create server_config.json in the install directory.');
    exit;
  end;

  if not LoadStringFromFile(ConfigPath, ConfigText) then
    exit;

  LowerText := Lowercase(ConfigText);
  KeyPos := Pos(Lowercase(BaseUrlKey), LowerText);
  if KeyPos > 0 then
  begin
    ColonPos := KeyPos + Length(BaseUrlKey);
    while (ColonPos <= Length(ConfigText)) and
      ((ConfigText[ColonPos] = ' ') or (ConfigText[ColonPos] = #9) or
       (ConfigText[ColonPos] = #10) or (ConfigText[ColonPos] = #13)) do
      ColonPos := ColonPos + 1;
    if (ColonPos > Length(ConfigText)) or (ConfigText[ColonPos] <> ':') then
      exit;

    ValueStart := ColonPos + 1;
    while (ValueStart <= Length(ConfigText)) and
      ((ConfigText[ValueStart] = ' ') or (ConfigText[ValueStart] = #9) or
       (ConfigText[ValueStart] = #10) or (ConfigText[ValueStart] = #13)) do
      ValueStart := ValueStart + 1;
    if (ValueStart > Length(ConfigText)) or (ConfigText[ValueStart] <> '"') then
      exit;

    ValueEnd := ValueStart + 1;
    while ValueEnd <= Length(ConfigText) do
    begin
      if (ConfigText[ValueEnd] = '"') and (ConfigText[ValueEnd - 1] <> '\') then
        break;
      ValueEnd := ValueEnd + 1;
    end;
    if ValueEnd > Length(ConfigText) then
      exit;

    ConfigText := Copy(ConfigText, 1, ValueStart) + DefaultBaseUrl +
      Copy(ConfigText, ValueEnd, Length(ConfigText));
  end
  else
  begin
    { Add baseUrl while preserving any saved outlet assignments. }
    InsertPos := Length(ConfigText);
    while (InsertPos > 0) and
      ((ConfigText[InsertPos] = ' ') or (ConfigText[InsertPos] = #9) or
       (ConfigText[InsertPos] = #10) or (ConfigText[InsertPos] = #13)) do
      InsertPos := InsertPos - 1;
    if (InsertPos = 0) or (ConfigText[InsertPos] <> '}') then
      exit;

    I := InsertPos - 1;
    while (I > 0) and
      ((ConfigText[I] = ' ') or (ConfigText[I] = #9) or
       (ConfigText[I] = #10) or (ConfigText[I] = #13)) do
      I := I - 1;
    Prefix := ',';
    if (I = 0) or (ConfigText[I] = '{') then
      Prefix := '';
    ConfigText := Copy(ConfigText, 1, InsertPos - 1) + Prefix +
      '"baseUrl":"' + DefaultBaseUrl + '"' + Copy(ConfigText, InsertPos,
      Length(ConfigText));
  end;

  SaveOk := SaveStringToFile(ConfigPath, ConfigText, False);
  if not SaveOk then
    Log('Could not update the backend server port in server_config.json.');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    UpdateLocalServerConfig;
end;
