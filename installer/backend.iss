[Setup]
AppName=INVINS
AppVersion=1.1.33
AppPublisher=Webline Infosoft Pvt. Ltd.
DefaultDirName={pf}\Inventory
DefaultGroupName=Inventory
OutputBaseFilename=backend_Installer
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin

[Files]

Source: "D:\inventory\installer\Output\Inventory_Installer.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\installer\server.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\installer\encrypt.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\inventory\installer\play_store_512.ico"; DestDir: "{app}\resources"; Flags: ignoreversion

Source: "D:\inventory\installer\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "D:\inventory\installer\postgresql-18.1-2-windows-x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall


[Run]

; Install VC++
Filename: "{tmp}\vc_redist.x64.exe"; \
Parameters: "/install /quiet /norestart"; \
StatusMsg: "Installing Visual C++ Runtime..."; \
Flags: waituntilterminated runhidden


[Code]

var
  DbPage: TInputQueryWizardPage;

procedure InitializeWizard;
begin
  DbPage :=
    CreateInputQueryPage(
      wpSelectDir,
      'Database Configuration',
      'PostgreSQL Settings',
      'Enter database name and PostgreSQL password.'
    );

  DbPage.Add('Database Name:', False);
  DbPage.Add('PostgreSQL Password:', True);

  DbPage.Values[0] := 'POSINV';
end;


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


procedure CreateConfigFile(DbName, DbPassword: String);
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
    '"db_user":"postgres",' +
    '"db_password":"' + DbPassword + '",' +
    '"JWT_SECRET":"' + JwtSecret + '"' +
    '}';

  SaveStringToFile(ConfigPath, Content, False);
end;


{ ✅ CHECK IF POSTGRES EXISTS }
function IsPostgresInstalled(): Boolean;
begin
  Result := DirExists(ExpandConstant('{pf}\PostgreSQL\18'));
end;


{ ✅ INSTALL ONLY IF NOT EXISTS }
procedure InstallPostgres(DbPassword: String);
var
  ResultCode: Integer;
begin
  Exec(
    ExpandConstant('{tmp}\postgresql-18.1-2-windows-x64.exe'),
    '--mode unattended --superpassword "' + DbPassword + '"',
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;


{ ✅ FORCE PASSWORD RESET }
procedure SetPostgresPassword(DbPassword: String);
var
  ResultCode: Integer;
  PgBin: String;
begin
  PgBin := ExpandConstant('{pf}\PostgreSQL\18\bin\');

  Exec(
    'cmd.exe',
    '/c "' + PgBin + 'psql.exe" -U postgres -c "ALTER USER postgres WITH PASSWORD ''' + DbPassword + ''';"',
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;


{ ✅ CREATE DB ONLY IF NOT EXISTS }
procedure CreateDatabase(DbName, DbPassword: String);
var
  ResultCode: Integer;
  PgBin: String;
begin
  PgBin := ExpandConstant('{pf}\PostgreSQL\18\bin\');

  Exec(
    'cmd.exe',
    '/c set PGPASSWORD=' + DbPassword +
    ' && "' + PgBin + 'psql.exe" -U postgres -tc "SELECT 1 FROM pg_database WHERE datname=''' + DbName + '''" | findstr 1 || "' +
    PgBin + 'createdb.exe" -U postgres ' + DbName,
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;


procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  DbName: String;
  DbPassword: String;
begin
  if CurStep = ssPostInstall then
  begin
    DbName := DbPage.Values[0];
    DbPassword := DbPage.Values[1];

    { ✅ INSTALL POSTGRES ONLY IF NOT INSTALLED }
    if not IsPostgresInstalled() then
    begin
      InstallPostgres(DbPassword);

      { wait for service }
      Exec('cmd.exe','/c timeout /t 15','',SW_HIDE,ewWaitUntilTerminated,ResultCode);
    end;

    { ✅ ALWAYS ENSURE PASSWORD }
    SetPostgresPassword(DbPassword);

    { ✅ CREATE DATABASE SAFE }
    CreateDatabase(DbName, DbPassword);

    { ✅ CREATE CONFIG }
    CreateConfigFile(DbName, DbPassword);

    { encrypt config }
    Exec(
      ExpandConstant('{app}\encrypt.exe'),
      '',
      '',
      SW_HIDE,
      ewWaitUntilTerminated,
      ResultCode
    );

    DeleteFile(ExpandConstant('{app}\config.json'));

    { install UI }
    Exec(
      ExpandConstant('{app}\Inventory_Installer.exe'),
      '/install /quiet /norestart',
      '',
      SW_HIDE,
      ewWaitUntilTerminated,
      ResultCode
    );

    { start backend }
    Exec(
      ExpandConstant('{app}\server.exe'),
      '',
      '',
      SW_HIDE,
      ewNoWait,
      ResultCode
    );

    { start UI }
    Exec(
      ExpandConstant('{app}\inventory.exe'),
      '',
      '',
      SW_SHOW,
      ewNoWait,
      ResultCode
    );
  end;
end;