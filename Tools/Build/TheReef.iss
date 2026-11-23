[Setup]
AppId={{80AB3ECF-F598-4574-ABC8-C70DD46DCC4E}
AppName=The Reef
AppVersion={#ReleaseVersion}
AppPublisher=Figishe
DefaultDirName=C:\GOG Games\Gothic
AppendDefaultDirName=no
DisableDirPage=no
DisableProgramGroupPage=yes
DisableReadyPage=yes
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
ru.LanguageTitle=Языки игры
ru.TextLanguage=Язык текста
ru.SpeechLanguage=Язык озвучки
ru.NoSpeech=Без озвучки
ru.MissingStarter=В выбранной папке нет System\GothicStarter.exe. Возможно, это не папка Gothic 1 или в ней отсутствует PlayerKit. The Reef может не запуститься. Продолжить установку в эту папку?
ru.StartInstructions=Запусти GothicStarter.exe и выбери The Reef.
pl.LanguageTitle=Języki gry
pl.TextLanguage=Język tekstu
pl.SpeechLanguage=Język dubbingu
pl.NoSpeech=Bez dubbingu
pl.MissingStarter=W wybranym folderze nie ma pliku System\GothicStarter.exe. Być może to nie jest folder z grą Gothic 1 albo brakuje w nim PlayerKita. The Reef może się nie uruchomić. Czy kontynuować instalację w tym folderze?
pl.StartInstructions=Uruchom GothicStarter.exe i wybierz The Reef.
en.LanguageTitle=Game languages
en.TextLanguage=Text language
en.SpeechLanguage=Voice language
en.NoSpeech=No voice acting
en.MissingStarter=The selected folder does not contain System\GothicStarter.exe. It may not be the Gothic 1 folder, or PlayerKit may be missing. The Reef might not start. Continue installing to this folder?
en.StartInstructions=Open GothicStarter.exe and select The Reef.

[Files]
Source: "{#PayloadDir}\Data\ModVDF\TheReef_Common.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_Common.mod"; Flags: ignoreversion
Source: "{#PayloadDir}\Data\ModVDF\TheReef_scripts_ru.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_scripts_ru.mod"; Flags: ignoreversion; Check: not UsePolish
Source: "{#PayloadDir}\Data\ModVDF\TheReef_scripts_pl.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_scripts_pl.mod"; Flags: ignoreversion; Check: UsePolish
Source: "{#PayloadDir}\System\TheReef_ru.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: not UsePolish and UseSpeech
Source: "{#PayloadDir}\System\TheReef_pl.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: UsePolish and UseSpeech
Source: "{#PayloadDir}\System\TheReef_ru_no_speech.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: not UsePolish and not UseSpeech
Source: "{#PayloadDir}\System\TheReef_pl_no_speech.ini"; DestDir: "{app}\System"; DestName: "TheReef_Standalone.ini"; Flags: ignoreversion; Check: UsePolish and not UseSpeech
#if FileExists(PayloadDir + "\System\TheReef_Standalone_ru.rtf")
Source: "{#PayloadDir}\System\TheReef_Standalone_ru.rtf"; DestDir: "{app}\System"; Flags: ignoreversion; Check: not UsePolish
#endif
#if FileExists(PayloadDir + "\System\TheReef_Standalone_pl.rtf")
Source: "{#PayloadDir}\System\TheReef_Standalone_pl.rtf"; DestDir: "{app}\System"; Flags: ignoreversion; Check: UsePolish
#endif
Source: "{#PayloadDir}\System\TheReef_Standalone.ico"; DestDir: "{app}\System"; Flags: ignoreversion
Source: "{#PayloadDir}\_work\Data\Video\*"; DestDir: "{app}\_work\Data\Video"; Flags: ignoreversion recursesubdirs
Source: "{#PayloadDir}\LICENSE.md"; DestDir: "{app}\TheReef"; Flags: ignoreversion
Source: "{#PayloadDir}\THIRD_PARTY.md"; DestDir: "{app}\TheReef"; Flags: ignoreversion
Source: "{#PayloadDir}\LICENSES\*"; DestDir: "{app}\TheReef\LICENSES"; Flags: ignoreversion recursesubdirs
Source: "{#PayloadDir}\Data\ModVDF\TheReef_Speech_ru.mod"; DestDir: "{app}\Data\ModVDF"; DestName: "TheReef_Standalone_Speech_ru.mod"; Flags: ignoreversion solidbreak; Check: UseSpeech

[InstallDelete]
Type: files; Name: "{app}\Data\ModVDF\TheReef_Standalone_Speech_ru.mod"; Check: not UseSpeech

[Messages]
ru.SelectDirDesc=Выберите папку, в которой уже установлена Gothic 1.
pl.SelectDirDesc=Wybierz folder, w którym jest już zainstalowana gra Gothic 1.
en.SelectDirDesc=Select the folder where Gothic 1 is already installed.
ru.FinishedLabel={cm:StartInstructions}
pl.FinishedLabel={cm:StartInstructions}
en.FinishedLabel={cm:StartInstructions}

[Code]
var
  LanguagePage: TWizardPage;
  TextChoice, SpeechChoice: TNewComboBox;
  TextFlag, SpeechFlag: TBitmapImage;

function UsePolish: Boolean;
begin
  Result := TextChoice.ItemIndex = 1;
end;

function UseSpeech: Boolean;
begin
  Result := SpeechChoice.ItemIndex = 0;
end;

procedure DrawFlag(Choice: TNewComboBox; Flag: TBitmapImage; Polish: Boolean);
var
  Canvas: TCanvas;
  Width, Height: Integer;
begin
  Height := Choice.Height;
  Width := Height * 3 div 2;
  Flag.SetBounds(Choice.Left + Choice.Width + ScaleX(8), Choice.Top, Width, Height);
  Flag.Bitmap.Width := Width;
  Flag.Bitmap.Height := Height;
  Canvas := Flag.Bitmap.Canvas;
  Canvas.Pen.Style := psClear;
  Canvas.Brush.Color := clWhite;
  Canvas.Rectangle(0, 0, Width, Height);
  if Polish then
  begin
    Canvas.Brush.Color := $003C14DC;
    Canvas.Rectangle(0, Height div 2, Width, Height);
  end
  else
  begin
    Canvas.Brush.Color := $00A63900;
    Canvas.Rectangle(0, Height div 3, Width, Height * 2 div 3);
    Canvas.Brush.Color := $002B28D5;
    Canvas.Rectangle(0, Height * 2 div 3, Width, Height);
  end;
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Color := clGray;
  Canvas.Rectangle(0, 0, Width, Height);
  Canvas.Brush.Style := bsSolid;
  Flag.Invalidate;
end;

procedure LanguageSelectionChanged(Sender: TObject);
begin
  DrawFlag(TextChoice, TextFlag, UsePolish);
  SpeechFlag.Visible := UseSpeech;
end;

procedure AddLanguageSelector(const Caption: String; Top: Integer;
  var Choice: TNewComboBox; var Flag: TBitmapImage);
var
  FieldLabel: TNewStaticText;
begin
  FieldLabel := TNewStaticText.Create(LanguagePage);
  FieldLabel.Parent := LanguagePage.Surface;
  FieldLabel.Left := ScaleX(4);
  FieldLabel.Top := Top;
  FieldLabel.Caption := Caption;

  Choice := TNewComboBox.Create(LanguagePage);
  Choice.Parent := LanguagePage.Surface;
  Choice.Style := csDropDownList;
  Choice.Left := FieldLabel.Left;
  Choice.Top := FieldLabel.Top + FieldLabel.Height + ScaleY(4);
  Choice.Width := ScaleX(210);
  FieldLabel.FocusControl := Choice;

  Flag := TBitmapImage.Create(LanguagePage);
  Flag.Parent := LanguagePage.Surface;
end;

procedure InitializeWizard;
var
  DirRowOffset: Integer;
begin
  WizardForm.SelectDirLabel.Hide;
  WizardForm.SelectDirBrowseLabel.Hide;
  WizardForm.SelectDirBitmapImage.Hide;
  DirRowOffset := WizardForm.DirEdit.Top - ScaleY(4);
  WizardForm.DirEdit.Top := WizardForm.DirEdit.Top - DirRowOffset;
  WizardForm.DirBrowseButton.Top := WizardForm.DirBrowseButton.Top - DirRowOffset;

  LanguagePage := CreateCustomPage(wpSelectDir, CustomMessage('LanguageTitle'), '');
  AddLanguageSelector(CustomMessage('TextLanguage'), 0, TextChoice, TextFlag);
  TextChoice.Items.Add('Русский');
  TextChoice.Items.Add('Polski');
  if CompareText(ExpandConstant('{param:GAMELANG|' + ActiveLanguage + '}'), 'pl') = 0 then
    TextChoice.ItemIndex := 1
  else
    TextChoice.ItemIndex := 0;

  AddLanguageSelector(CustomMessage('SpeechLanguage'),
    TextChoice.Top + TextChoice.Height + ScaleY(14), SpeechChoice, SpeechFlag);
  SpeechChoice.Items.Add('Русский');
  SpeechChoice.Items.Add(CustomMessage('NoSpeech'));
  SpeechChoice.ItemIndex := 0;

  TextChoice.OnChange := @LanguageSelectionChanged;
  SpeechChoice.OnChange := @LanguageSelectionChanged;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = LanguagePage.ID then
  begin
    DrawFlag(SpeechChoice, SpeechFlag, False);
    LanguageSelectionChanged(nil);
    WizardForm.NextButton.Caption := SetupMessage(msgButtonInstall);
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = wpSelectDir) and
    not FileExists(AddBackslash(WizardDirValue) + 'System\GothicStarter.exe') then
  begin
    if WizardSilent then
      Log('The selected directory does not contain System\GothicStarter.exe.')
    else
      Result := MsgBox(CustomMessage('MissingStarter'), mbConfirmation,
        MB_YESNO or MB_DEFBUTTON2) = IDYES;
  end;
end;
