; =====================================================================
; Instalador do Rathyon — Inno Setup 6.x
; Consulta a API do GitHub para obter a release mais recente,
; compara com a versão instalada e só então baixa e instala.
; =====================================================================

[Setup]
AppName=Rathyon
AppVersion={code:GetDownloadedVersion}
AppPublisher=fumiko0701
AppPublisherURL=https://github.com/fumiko0701/rathyon
AppSupportURL=https://github.com/fumiko0701/rathyon
AppUpdatesURL=https://github.com/fumiko0701/rathyon

DefaultDirName={localappdata}\Programs\Rathyon
DisableProgramGroupPage=yes
PrivilegesRequired=lowest

OutputDir=Output
OutputBaseFilename=rathyon_setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
LicenseFile=License.txt
ChangesAssociations=yes

UninstallDisplayIcon={app}\rathyon.exe

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Components]
Name: "core"; Description: "Rathyon (obrigatório)"; Types: full compact custom; Flags: fixed
Name: "path"; Description: "Adicionar ao PATH do Windows"; Types: full
Name: "assoc"; Description: "Associar arquivos .ra ao Rathyon"; Types: full
Name: "vscode"; Description: "Instalar/atualizar extensão do VSCode"; Types: full; Check: ShouldOfferVSCodeComponent

[Files]
; Os arquivos são baixados para {tmp} pelo [Code]. O flag "external" faz o Inno Setup
; copiá-los de {tmp} para {app} durante a instalação. Observação: NÃO é permitido
; combinar "external" com "deleteafterinstall" — a limpeza do zip é feita manualmente.
Source: "{tmp}\rathyon.exe"; DestDir: "{app}"; Flags: external ignoreversion; Components: core
Source: "{tmp}\vscode_rathyon.zip"; DestDir: "{app}"; Flags: external ignoreversion; Components: vscode

[Registry]
Root: HKCU; Subkey: "Software\Classes\.ra"; ValueType: string; ValueName: ""; ValueData: "Rathyon.Arquivo"; Flags: uninsdeletevalue; Components: assoc
Root: HKCU; Subkey: "Software\Classes\Rathyon.Arquivo"; ValueType: string; ValueName: ""; ValueData: "Programa Rathyon"; Flags: uninsdeletekey; Components: assoc
Root: HKCU; Subkey: "Software\Classes\Rathyon.Arquivo\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\rathyon.exe,0"; Flags: uninsdeletekey; Components: assoc
Root: HKCU; Subkey: "Software\Classes\Rathyon.Arquivo\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\rathyon.exe"" ""%1"""; Flags: uninsdeletekey; Components: assoc

Root: HKCU; Subkey: "Software\Rathyon"; ValueType: string; ValueName: "InstallPath"; ValueData: "{app}"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Rathyon"; ValueType: string; ValueName: "Version"; ValueData: "{code:GetDownloadedVersion}"; Flags: uninsdeletekey

[UninstallRun]
Filename: "taskkill.exe"; Parameters: "/F /IM rathyon.exe"; Flags: runhidden; RunOnceId: "KillRathyon"

[Code]
// =====================================================================
// Variáveis globais e constantes
// =====================================================================
var
  DownloadPage: TDownloadWizardPage;
  LatestExeUrl, LatestExtUrl: String;
  LatestVersion: String;

const
  REPO = 'fumiko0701/rathyon';
  API_URL = 'https://api.github.com/repos/' + REPO + '/releases/latest';

// =====================================================================
// 1) Funções auxiliares puras (sem dependência de outras funções)
// =====================================================================

function ExtractJsonValue(const Json, Field: String): String;
var
  P, StartPos, EndPos: Integer;
begin
  Result := '';
  P := Pos('"' + Field + '":"', Json);
  if P = 0 then Exit;
  StartPos := P + Length('"' + Field + '":"');
  EndPos := StartPos;
  while (EndPos <= Length(Json)) and (Json[EndPos] <> '"') do
    Inc(EndPos);
  Result := Copy(Json, StartPos, EndPos - StartPos);
end;

function CompareVersion(V1, V2: String): Integer;
var
  P1, P2, N1, N2: Integer;
  S1, S2: String;
begin
  Result := 0;
  while (V1 <> '') or (V2 <> '') do
  begin
    P1 := Pos('.', V1);
    if P1 = 0 then begin S1 := V1; V1 := ''; end
    else begin S1 := Copy(V1, 1, P1 - 1); V1 := Copy(V1, P1 + 1, Length(V1)); end;

    P2 := Pos('.', V2);
    if P2 = 0 then begin S2 := V2; V2 := ''; end
    else begin S2 := Copy(V2, 1, P2 - 1); V2 := Copy(V2, P2 + 1, Length(V2)); end;

    N1 := StrToIntDef(S1, 0);
    N2 := StrToIntDef(S2, 0);

    if N1 < N2 then begin Result := -1; Exit; end;
    if N1 > N2 then begin Result := 1; Exit; end;
  end;
end;

// =====================================================================
// 2) Detecção (IsVSCodeInstalled ANTES de qualquer uso)
// =====================================================================

function IsVSCodeInstalled: Boolean;
begin
  Result := DirExists(ExpandConstant('{%USERPROFILE}\.vscode\extensions'));
end;

// Usado no [Components] para só exibir o componente VSCode se:
// (a) o VSCode está instalado E (b) a release tem o zip da extensão.
function ShouldOfferVSCodeComponent: Boolean;
begin
  Result := IsVSCodeInstalled and (LatestExtUrl <> '');
end;

// =====================================================================
// 3) Path
// =====================================================================

function NeedsAddPath(Param: string): Boolean;
var
  OrigPath: string;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', OrigPath) then
  begin
    Result := True;
    exit;
  end;
  Result := Pos(';' + Lowercase(Param) + ';', ';' + Lowercase(OrigPath) + ';') = 0;
end;

// =====================================================================
// 4) Instalação da extensão do VSCode
// =====================================================================

procedure InstallVSCodeExtension;
var
  ResultCode: Integer;
  Cmd, ZipPath: String;
begin
  ZipPath := ExpandConstant('{app}\vscode_rathyon.zip');

  // Guard: sem versão ou zip inexistente, aborta silenciosamente.
  if (LatestVersion = '') or (not FileExists(ZipPath)) then
  begin
    Log('Extensão do VSCode não instalada: versão ou zip ausente.');
    Exit;
  end;

  Cmd := '-NoProfile -ExecutionPolicy Bypass -Command "' +
         '$zip=''' + ZipPath + '''; ' +
         '$dest=''' + ExpandConstant('{%USERPROFILE}\.vscode\extensions') + '''; ' +
         '$tmp=Join-Path $env:TEMP ''rathyon_ext_tmp''; ' +
         'if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }; ' +
         'Expand-Archive -Path $zip -DestinationPath $tmp -Force; ' +
         '$origem = Get-ChildItem $tmp -Directory | Select-Object -First 1; ' +
         'if (-not $origem) { $origem = Get-Item $tmp }; ' +
         '$final = Join-Path $dest ''fumiko0701.rathyon-' + LatestVersion + '''; ' +
         'if (Test-Path $final) { Remove-Item $final -Recurse -Force }; ' +
         'Move-Item $origem.FullName $final; ' +
         'Remove-Item $tmp -Recurse -Force"';

  Exec('powershell.exe', Cmd, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  // Limpa o zip depois da extração (não podemos usar deleteafterinstall com external).
  DeleteFile(ZipPath);
end;

// =====================================================================
// 5) Consulta à API do GitHub
// =====================================================================

procedure FetchLatestRelease;
var
  WinHttpReq: Variant;
  Json, AssetsJson, TagName, AssetName: String;
  P, StartPos, EndPos: Integer;
begin
  LatestExeUrl := '';
  LatestExtUrl := '';
  LatestVersion := '';

  try
    WinHttpReq := CreateOleObject('WinHttp.WinHttpRequest.5.1');
    WinHttpReq.Open('GET', API_URL, False);
    WinHttpReq.SetRequestHeader('User-Agent', 'Rathyon-Setup');
    WinHttpReq.Send;
    Json := WinHttpReq.ResponseText;
  except
    Log('Falha ao consultar a API do GitHub: ' + GetExceptionMessage);
    Exit;
  end;

  TagName := ExtractJsonValue(Json, 'tag_name');
  if TagName = '' then
  begin
    Log('Campo tag_name não encontrado no JSON.');
    Exit;
  end;

  P := Pos('"assets":', Json);
  if P = 0 then
  begin
    Log('Seção assets não encontrada.');
    Exit;
  end;
  AssetsJson := Copy(Json, P, Length(Json));

  // Executável
  StartPos := Pos('"name":"rathyon_v', AssetsJson);
  if StartPos > 0 then
  begin
    StartPos := StartPos + Length('"name":"');
    EndPos := StartPos;
    while (EndPos <= Length(AssetsJson)) and (AssetsJson[EndPos] <> '"') do
      Inc(EndPos);
    AssetName := Copy(AssetsJson, StartPos, EndPos - StartPos);
    LatestVersion := Copy(AssetName, Length('rathyon_v') + 1, Length(AssetName) - Length('rathyon_v') - Length('.exe'));
    LatestExeUrl := 'https://github.com/' + REPO + '/releases/download/' + TagName + '/' + AssetName;
    Log('Executável encontrado: ' + AssetName + ' (versão ' + LatestVersion + ')');
  end
  else
    Log('Asset do executável (rathyon_v*.exe) não encontrado.');

  // Extensão do VSCode
  StartPos := Pos('"name":"vscode_rathyon_v', AssetsJson);
  if StartPos > 0 then
  begin
    StartPos := StartPos + Length('"name":"');
    EndPos := StartPos;
    while (EndPos <= Length(AssetsJson)) and (AssetsJson[EndPos] <> '"') do
      Inc(EndPos);
    AssetName := Copy(AssetsJson, StartPos, EndPos - StartPos);
    LatestExtUrl := 'https://github.com/' + REPO + '/releases/download/' + TagName + '/' + AssetName;
    Log('Extensão encontrada: ' + AssetName);
  end;
end;

// =====================================================================
// 6) Versão instalada / função para o registry
// =====================================================================

function GetInstalledVersion: String;
var
  InstallPath: String;
begin
  Result := '';
  if RegQueryStringValue(HKCU, 'Software\Rathyon', 'Version', Result) then Exit;
  // Sem registro de versão: trata como não instalado para forçar atualização.
  if RegQueryStringValue(HKCU, 'Software\Rathyon', 'InstallPath', InstallPath) then
    Result := '';
end;

function GetDownloadedVersion(Param: String): String;
begin
  Result := LatestVersion;
end;

// =====================================================================
// 7) Eventos do wizard (InitializeWizard, NextButtonClick, InitializeSetup)
// =====================================================================

function OnDownloadProgress(const Url, FileName: String; const Progress, ProgressMax: Int64): Boolean;
begin
  Result := True;
end;

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    SetupMessage(msgWizardPreparing),
    SetupMessage(msgPreparingDesc),
    @OnDownloadProgress
  );
end;


function NextButtonClick(CurPageID: Integer): Boolean;
var
  ExePath: String;
  ExtPath: String;
begin
  Result := True;

  // O download deve acontecer antes da instalação,
  // quando o usuário confirma a página de preparação.
  if CurPageID = wpReady then
  begin
    DownloadPage.Clear;

    ExePath := ExpandConstant('{tmp}\rathyon.exe');
    ExtPath := ExpandConstant('{tmp}\vscode_rathyon.zip');

    // Executável principal obrigatório
    if LatestExeUrl = '' then
    begin
      MsgBox(
        'Não foi possível encontrar o executável Rathyon na release do GitHub.',
        mbError, MB_OK
      );
      Result := False;
      Exit;
    end;

    DownloadPage.Add(LatestExeUrl, 'rathyon.exe', '');

    // Extensão opcional
    if IsComponentSelected('vscode') and
       IsVSCodeInstalled and
       (LatestExtUrl <> '') then
    begin
      DownloadPage.Add(LatestExtUrl, 'vscode_rathyon.zip', '');
    end;

    DownloadPage.Show;
    try
      try
        DownloadPage.Download;

        // Confirma que o executável realmente foi baixado.
        if not FileExists(ExePath) then
        begin
          RaiseException(
            'O download terminou, mas rathyon.exe não foi encontrado.'
          );
        end;

        // Confirmação adicional da extensão, se selecionada.
        if IsComponentSelected('vscode') and
           IsVSCodeInstalled and
           (LatestExtUrl <> '') and
           (not FileExists(ExtPath)) then
        begin
          RaiseException(
            'O download da extensão do VSCode não foi encontrado.'
          );
        end;

      except
        SuppressibleMsgBox(
          AddPeriod(GetExceptionMessage),
          mbCriticalError, MB_OK, IDOK
        );
        Result := False;
      end;
    finally
      DownloadPage.Hide;
    end;
  end;
end;


function InitializeSetup(): Boolean;
var
  InstalledVer: String;
  Cmp: Integer;
begin
  Result := True;

  FetchLatestRelease;

  if LatestVersion = '' then
  begin
    Log('Não foi possível determinar a versão mais recente. Prosseguindo sem verificação.');
    Exit;
  end;

  InstalledVer := GetInstalledVersion;

  if InstalledVer <> '' then
  begin
    Cmp := CompareVersion(LatestVersion, InstalledVer);
    if Cmp <= 0 then
    begin
      MsgBox('Você já possui a versão mais recente do Rathyon (' + InstalledVer + ').' + #13#10 +
             'Nenhuma instalação é necessária.', mbInformation, MB_OK);
      Result := False;
      Exit;
    end
    else
      Log('Atualização disponível: ' + InstalledVer + ' → ' + LatestVersion);
  end
  else
    Log('Nenhuma versão instalada detectada. Prosseguindo com a instalação.');
end;

// =====================================================================
// 8) Eventos de instalação/desinstalação (usam funções acima já definidas)
// =====================================================================

procedure CurStepChanged(CurStep: TSetupStep);
var
  CurrentPath, AppDir: String;
begin
  if CurStep = ssPostInstall then
  begin
    if IsComponentSelected('path') then
    begin
      AppDir := ExpandConstant('{app}');
      if NeedsAddPath(AppDir) then
      begin
        if not RegQueryStringValue(HKCU, 'Environment', 'Path', CurrentPath) then
          CurrentPath := '';
        if CurrentPath <> '' then
          CurrentPath := CurrentPath + ';' + AppDir
        else
          CurrentPath := AppDir;
        RegWriteExpandStringValue(HKCU, 'Environment', 'Path', CurrentPath);
      end;
    end;

    if IsComponentSelected('vscode') and IsVSCodeInstalled and (LatestExtUrl <> '') then
      InstallVSCodeExtension;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  OldPath, NewPath, Part: String;
  Parts: TStringList;
  I: Integer;
  ExtFolder: String;
  InstalledVer: String;
begin
  if CurUninstallStep = usUninstall then
  begin
    if RegQueryStringValue(HKCU, 'Environment', 'Path', OldPath) then
    begin
      Parts := TStringList.Create;
      try
        Parts.Delimiter := ';';
        Parts.StrictDelimiter := True;
        Parts.DelimitedText := OldPath;
        NewPath := '';
        for I := 0 to Parts.Count - 1 do
        begin
          Part := Trim(Parts[I]);
          if (Part <> '') and (CompareText(Part, ExpandConstant('{app}')) <> 0) then
          begin
            if NewPath <> '' then NewPath := NewPath + ';';
            NewPath := NewPath + Part;
          end;
        end;
        if NewPath <> OldPath then
          RegWriteExpandStringValue(HKCU, 'Environment', 'Path', NewPath);
      finally
        Parts.Free;
      end;
    end;

    if RegQueryStringValue(HKCU, 'Software\Rathyon', 'Version', InstalledVer) then
    begin
      ExtFolder := ExpandConstant('{%USERPROFILE}\.vscode\extensions\fumiko0701.rathyon-' + InstalledVer);
      if DirExists(ExtFolder) then
        DelTree(ExtFolder, True, True, True);
    end;
  end;
end;