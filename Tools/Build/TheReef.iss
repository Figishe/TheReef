[Setup]
AppId={{80AB3ECF-F598-4574-ABC8-C70DD46DCC4E}
AppName=The Reef
AppVersion={#ReleaseVersion}
AppPublisher=Figishe
DefaultDirName=C:\GOG Games\Gothic
AppendDefaultDirName=no
DisableDirPage=no
DisableProgramGroupPage=yes
DirExistsWarning=no
PrivilegesRequiredOverridesAllowed=commandline
UninstallFilesDir={app}\TheReef
UninstallDisplayIcon={app}\System\TheReef_Standalone.ico
SetupIconFile={#PayloadDir}\System\TheReef_Standalone.ico
WizardStyle=modern
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "pl"; MessagesFile: "compiler:Languages\Polish.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
ru.LanguageTitle=Язык игры
ru.LanguageDescription=Выбери язык игрового текста.
ru.Voice=Озвучка русская для обоих языков.
ru.BadFolder=Выбери корневую папку установленной Gothic 1.
ru.MissingStarter=В папке System нет GothicStarter.exe. Установи PlayerKit или Union для Gothic 1 и повтори установку.
ru.StartInstructions=Запусти GothicStarter.exe и выбери The Reef.
pl.LanguageTitle=Język gry
pl.LanguageDescription=Wybierz język tekstu w grze.
pl.Voice=Dialogi mają rosyjską ścieżkę głosową w obu wersjach.
pl.BadFolder=Wybierz główny folder zainstalowanej gry Gothic 1.
pl.MissingStarter=Brak pliku GothicStarter.exe w folderze System. Zainstaluj PlayerKit lub Union dla Gothic 1 i spróbuj ponownie.
pl.StartInstructions=Uruchom GothicStarter.exe i wybierz The Reef.
en.LanguageTitle=Game language
en.LanguageDescription=Choose the language of the in-game text.
en.Voice=Both versions use Russian voice acting.
en.BadFolder=Select the root of an installed copy of Gothic 1.
en.MissingStarter=GothicStarter.exe is missing from System. Install PlayerKit or Union for Gothic 1 and try again.
en.StartInstructions=Open GothicStarter.exe and select The Reef.

[Files]
Source: "{#PayloadDir}\Data\ModVDF\TheReef_Common.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_Common.mod"; Flags: ignoreversion
Source: "{#PayloadDir}\Data\ModVDF\TheReef_Speech_ru.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_Speech_ru.mod"; Flags: ignoreversion
Source: "{#PayloadDir}\Data\ModVDF\TheReef_scripts_ru.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_scripts_ru.mod"; Flags: ignoreversion; Check: UseRussian
Source: "{#PayloadDir}\Data\ModVDF\TheReef_scripts_pl.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_scripts_pl.mod"; Flags: ignoreversion; Check: UsePolish
Source: "{#PayloadDir}\System\TheReef_ru.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: UseRussian
Source: "{#PayloadDir}\System\TheReef_pl.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: UsePolish
Source: "{#PayloadDir}\System\TheReef_Standalone.ico"; DestDir: "{app}\System"; Flags: ignoreversion
Source: "{#PayloadDir}\_work\Data\Video\*"; DestDir: "{app}\_work\Data\Video"; Flags: ignoreversion recursesubdirs
Source: "{#PayloadDir}\LICENSE.md"; DestDir: "{app}\TheReef"; Flags: ignoreversion
Source: "{#PayloadDir}\THIRD_PARTY.md"; DestDir: "{app}\TheReef"; Flags: ignoreversion
Source: "{#PayloadDir}\LICENSES\*"; DestDir: "{app}\TheReef\LICENSES"; Flags: ignoreversion recursesubdirs

[Messages]
ru.FinishedLabel={cm:StartInstructions}
pl.FinishedLabel={cm:StartInstructions}
en.FinishedLabel={cm:StartInstructions}

[Code]
var
  GameLanguagePage: TInputOptionWizardPage;

function UsePolish: Boolean;
begin
  Result := GameLanguagePage.SelectedValueIndex = 1;
end;

function UseRussian: Boolean;
begin
  Result := not UsePolish;
end;

procedure InitializeWizard;
var
  PreviousLanguage: String;
begin
  GameLanguagePage := CreateInputOptionPage(wpSelectDir,
    CustomMessage('LanguageTitle'), CustomMessage('LanguageDescription'),
    CustomMessage('Voice'), True, False);
  GameLanguagePage.Add('Русский');
  GameLanguagePage.Add('Polski');
  PreviousLanguage := GetPreviousData('GameLanguage', ActiveLanguage);
  if CompareText(ExpandConstant('{param:GAMELANG|' + PreviousLanguage + '}'), 'pl') = 0 then
    GameLanguagePage.SelectedValueIndex := 1
  else
    GameLanguagePage.SelectedValueIndex := 0;
end;

function GothicFolderError: String;
var
  SystemDir: String;
begin
  Result := '';
  SystemDir := AddBackslash(WizardDirValue) + 'System\';
  if not FileExists(SystemDir + 'Gothic.exe') then
    Result := CustomMessage('BadFolder')
  else if not FileExists(SystemDir + 'GothicStarter.exe') then
    Result := CustomMessage('MissingStarter');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  ErrorText: String;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    ErrorText := GothicFolderError;
    Result := ErrorText = '';
    if not Result and not WizardSilent then
      MsgBox(ErrorText, mbError, MB_OK);
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := GothicFolderError;
end;

procedure RegisterPreviousData(PreviousDataKey: Integer);
begin
  if UsePolish then
    SetPreviousData(PreviousDataKey, 'GameLanguage', 'pl')
  else
    SetPreviousData(PreviousDataKey, 'GameLanguage', 'ru');
end;
