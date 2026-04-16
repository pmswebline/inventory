[Setup]
AppName=WeblineINV
AppVersion=1.1.33
AppPublisher=Webline
DefaultDirName={sd}\Inventory
DefaultGroupName=Inventory
OutputBaseFilename=backend_Installer
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64

[Files]
Source: "D:\inventory\installer\Output\Inventory_Installer.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\pms_backend\encrypt.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\installer\play_store_512.ico"; DestDir: "{app}\resources"; Flags: ignoreversion
Source: "D:\inventory\installer\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "D:\inventory\installer\postgresql-18.1-2-windows-x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Run]
; Install VC++ silently
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Visual C++ Runtime..."; Flags: waituntilterminated runhidden

[Registry]
Root: HKLM; Subkey: "SOFTWARE\Webline\Inventory"; Flags: uninsdeletekey
Root: HKLM; Subkey: "SOFTWARE\Webline"; Flags: uninsdeletekeyifempty

[UninstallDelete]
Type: files; Name: "{commonappdata}\Webline\security.dat"
Type: dirifempty; Name: "{commonappdata}\Webline"

[UninstallRun]
; REMOVE WINDOWS DEFENDER EXCLUSION ON UNINSTALL
Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -WindowStyle Hidden -Command ""Remove-MpPreference -ExclusionPath '{app}'"""; Flags: runhidden

[Code]
function GenerateJWTSecret(): String;
var
  i: Integer;
  chars: String;
begin
  chars := 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  Result := '';
  for i := 1 to 64 do
    Result := Result + chars[Random(Length(chars)) + 1];
end;

function ScramblePassword(P: String): String;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(P) do
    Result := Result + Format('%.2x', [Ord(P[i]) xor 115]); 
end;

function UnscramblePassword(H: String): String;
var
  i, Code: Integer;
begin
  Result := '';
  i := 1;
  while i < Length(H) do
  begin
    Code := StrToIntDef('$' + Copy(H, i, 2), 0);
    Result := Result + Chr(Code xor 115);
    i := i + 2;
  end;
end;

function GenerateSecurePassword(): String;
var
  i: Integer;
  chars: String;
begin
  chars := 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
  Result := '';
  for i := 1 to 16 do
    Result := Result + chars[Random(Length(chars)) + 1];
end;

procedure CreateConfigFile(DbName, DbUser, DbPassword: String);
var
  ConfigPath: String;
  Content: String;
  JwtSecret: String;
begin
  JwtSecret := GenerateJWTSecret();
  ConfigPath := ExpandConstant('{app}\config.json');

  Content :=
    '{' +
    '"db_host":"127.0.0.1",' +
    '"db_port":5432,' +
    '"db_database":"' + DbName + '",' +
    '"db_user":"' + DbUser + '",' +
    '"db_password":"' + DbPassword + '",' +
    '"JWT_SECRET":"' + JwtSecret + '"' +
    '}';

  SaveStringToFile(ConfigPath, Content, False);
end;

function IsPostgresInstalled(): Boolean;
begin
  Result := DirExists(ExpandConstant('{pf}\PostgreSQL\18'));
end;

procedure InstallPostgres(MasterPassword: String);
var
  ResultCode: Integer;
begin
  Exec(
    ExpandConstant('{tmp}\postgresql-18.1-2-windows-x64.exe'),
    '--mode unattended --superpassword "' + MasterPassword + '"',
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;

procedure SetupDedicatedDatabase(MasterPassword, DbName, AppUser, AppPassword: String);
var
  ResultCode: Integer;
  PgBin, BatPath, BatContent, LogPath: String;
begin
  PgBin := ExpandConstant('{sd}\Program Files\PostgreSQL\18\bin\');
  BatPath := ExpandConstant('{tmp}\setup_db.bat');
  LogPath := ExpandConstant('{app}\db_setup_log.txt');

  Exec('cmd.exe', '/c timeout /t 15', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  BatContent := 
    '@echo off' + #13#10 +
    'set "PGPASSWORD=' + MasterPassword + '"' + #13#10 +
    'cd /d "' + PgBin + '"' + #13#10 +
    'echo --- STARTING DATABASE SETUP --- > "' + LogPath + '" 2>&1' + #13#10 +
    
    'echo 1. Creating User... >> "' + LogPath + '" 2>&1' + #13#10 +
    'psql.exe -U postgres -c "CREATE ROLE ' + AppUser + ' WITH LOGIN PASSWORD ''' + AppPassword + ''';" >> "' + LogPath + '" 2>&1' + #13#10 +
    
    'echo 2. Updating Password... >> "' + LogPath + '" 2>&1' + #13#10 +
    'psql.exe -U postgres -c "ALTER ROLE ' + AppUser + ' WITH PASSWORD ''' + AppPassword + ''';" >> "' + LogPath + '" 2>&1' + #13#10 +
    
    'echo 3. Creating Database... >> "' + LogPath + '" 2>&1' + #13#10 +
    'psql.exe -U postgres -tc "SELECT 1 FROM pg_database WHERE datname=''' + DbName + '''" | findstr 1 || createdb.exe -U postgres -O ' + AppUser + ' ' + DbName + ' >> "' + LogPath + '" 2>&1' + #13#10 +
    
    'echo 4. Granting Privileges... >> "' + LogPath + '" 2>&1' + #13#10 +
    'psql.exe -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE ' + DbName + ' TO ' + AppUser + ';" >> "' + LogPath + '" 2>&1' + #13#10 +
    
    'echo --- SETUP COMPLETE --- >> "' + LogPath + '" 2>&1' + #13#10 +
    'exit /b 0';

  SaveStringToFile(BatPath, BatContent, False);
  
  Exec(BatPath, '', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  
  DeleteFile(BatPath);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  DbName, MasterPassword, AppUser, AppPassword, TokenFile: String;
  FileString: AnsiString;
begin
  { --- ADD WINDOWS DEFENDER EXCLUSION BEFORE EXTRACTING FILES --- }
  if CurStep = ssInstall then
  begin
    WizardForm.StatusLabel.Caption := 'Configuring Security Exclusions...';
    WizardForm.Refresh;
    
    { Create target directory early to ensure the exclusion path exists }
    ForceDirectories(ExpandConstant('{app}'));
    
    { Call PowerShell to add Defender Exclusion }
    Exec('powershell.exe', 
         '-ExecutionPolicy Bypass -WindowStyle Hidden -Command "Add-MpPreference -ExclusionPath ''' + ExpandConstant('{app}') + '''"', 
         '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;

  if CurStep = ssPostInstall then
  begin
    DbName := 'POSINV';
    AppUser := 'inv_admin';
    
    TokenFile := ExpandConstant('{commonappdata}\Webline\security.dat');

    if not RegQueryStringValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Webline\Inventory', 'DbToken', MasterPassword) then
    begin
      if LoadStringFromFile(TokenFile, FileString) then
      begin
        MasterPassword := String(FileString);
        RegWriteStringValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Webline\Inventory', 'DbToken', MasterPassword);
        MasterPassword := UnscramblePassword(MasterPassword);
      end
      else
      begin
        MasterPassword := GenerateSecurePassword();
        MasterPassword := ScramblePassword(MasterPassword);
        RegWriteStringValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Webline\Inventory', 'DbToken', MasterPassword);
        
        ForceDirectories(ExpandConstant('{commonappdata}\Webline'));
        SaveStringToFile(TokenFile, MasterPassword, False);
        
        MasterPassword := UnscramblePassword(MasterPassword);
      end;
    end
    else
    begin
      MasterPassword := UnscramblePassword(MasterPassword);
    end;
    
    AppPassword := GenerateSecurePassword();
    
    if not IsPostgresInstalled() then
    begin
      WizardForm.StatusLabel.Caption := 'Installing Database Engine (This may take a few minutes)...';
      WizardForm.Refresh; 
      
      InstallPostgres(MasterPassword);
      
      WizardForm.StatusLabel.Caption := 'Starting Database Engine...';
      WizardForm.Refresh;
      Exec('cmd.exe','/c timeout /t 15','',SW_HIDE,ewWaitUntilTerminated,ResultCode);
    end;

    WizardForm.StatusLabel.Caption := 'Configuring Secure Database Environments...';
    WizardForm.Refresh;
    SetupDedicatedDatabase(MasterPassword, DbName, AppUser, AppPassword);

    WizardForm.StatusLabel.Caption := 'Applying Encryption & Security Policies...';
    WizardForm.Refresh;
    CreateConfigFile(DbName, AppUser, AppPassword);

    Exec(
      ExpandConstant('{app}\encrypt.exe'),
      '',
      ExpandConstant('{app}'),
      SW_HIDE,
      ewWaitUntilTerminated,
      ResultCode
    );

    DeleteFile(ExpandConstant('{app}\config.json'));

    WizardForm.StatusLabel.Caption := 'Installing User Interface... Almost done!';
    WizardForm.Refresh;
    Exec(
      ExpandConstant('{app}\Inventory_Installer.exe'),
      '/install /quiet /norestart',
      '',
      SW_HIDE,
      ewWaitUntilTerminated,
      ResultCode
    );
  end;
end;