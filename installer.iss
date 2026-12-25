#ifndef AppVersion
  #define AppVersion Trim(FileRead(FileOpen("version.txt")))
#endif
#ifndef VersionNumeric
  #define VersionNumeric AppVersion
#endif
#ifndef AppName
  #define AppName "VacuumSeal"
#endif
#ifndef PreviousName
  #define PreviousName "BlubberBound"
#endif
#ifndef PackageId
  #define PackageId "{{596690BB-D4AC-4C45-A35A-5C39B158156C}"
#endif
#ifndef Executable
  #define Executable "VacuumSeal.exe"
#endif
#ifndef PayloadDirectory
  #define PayloadDirectory "VacuumSeal"
#endif
#ifndef PayloadRoot
  #define PayloadRoot "dist\" + PayloadDirectory
#endif
#ifndef InstallerName
  #define InstallerName "VacuumSeal-Setup"
#endif
#ifndef Publisher
  #define Publisher "mkiera"
#endif
#ifndef RepositoryUrl
  #define RepositoryUrl "https://github.com/mkiera/VacuumSeal"
#endif

[Setup]
AppId={#PackageId}
AppName={#AppName}
AppVersion={#AppVersion}
VersionInfoVersion={#VersionNumeric}
AppPublisher={#Publisher}
AppPublisherURL={#RepositoryUrl}
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\app\{#Executable}
OutputDir=dist_installer
OutputBaseFilename={#InstallerName}
SetupIconFile=icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
CloseApplications=yes
RestartApplications=no
UsePreviousAppDir=yes
UsePreviousGroup=no
UsePreviousTasks=yes

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "{#PayloadRoot}\*"; DestDir: "{app}\app"; Flags: ignoreversion recursesubdirs createallsubdirs

[Dirs]
Name: "{app}\app"; BeforeInstall: BackupPayload

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\app\{#Executable}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\app\{#Executable}"; WorkingDir: "{app}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\{#PreviousName}.exe"; ValueType: none; Flags: deletekey
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\{#Executable}"; ValueType: string; ValueData: "{app}\app\{#Executable}"; Flags: uninsdeletekey

[Run]
Filename: "{app}\app\{#Executable}"; WorkingDir: "{app}"; Flags: nowait runasoriginaluser

[Code]
var
  SavedPayload: String;
  LivePayload: String;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Backup: String;
begin
  Result := '';
  LivePayload := ExpandConstant('{app}\app');
  Backup := ExpandConstant('{app}\app.old');
  if DirExists(Backup) then begin
    if not DirExists(LivePayload) then begin
      if not RenameFile(Backup, LivePayload) then
        Result := 'The previous application could not be restored. Close the application and try again.';
    end else
      Result := 'An earlier installation left app.old beside the application. Keep a copy of that folder and remove it before retrying.';
  end;
end;

// [Files] no longer names the previous executable, so Setup would not close it.
procedure RegisterExtraCloseApplicationsResources();
var
  Previous: String;
begin
  Previous := ExpandConstant('{app}\app\{#PreviousName}.exe');
  if FileExists(Previous) then
  #if Ver >= 0x07000000
    RegisterExtraCloseApplicationsResource(Previous);
  #else
    RegisterExtraCloseApplicationsResource(False, Previous);
  #endif
end;

procedure RetargetShortcuts(Folder: String);
var
  Found: TFindRec;
  Shell, Link: Variant;
begin
  if not FindFirst(Folder + '\*.lnk', Found) then
    Exit;
  try
    Shell := CreateOleObject('WScript.Shell');
    repeat
      try
        Link := Shell.CreateShortcut(Folder + '\' + Found.Name);
        if CompareText(Link.TargetPath, ExpandConstant('{app}\app\{#PreviousName}.exe')) = 0 then begin
          Link.TargetPath := ExpandConstant('{app}\app\{#Executable}');
          Link.WorkingDirectory := ExpandConstant('{app}');
          Link.Save;
          Log('Retargeted shortcut: ' + Found.Name);
        end;
      except
        Log('Shortcut not updated: ' + Found.Name + ': ' + GetExceptionMessage);
      end;
    until not FindNext(Found);
  except
    Log('Shortcuts not updated: ' + GetExceptionMessage);
  finally
    FindClose(Found);
  end;
end;

procedure ReplacePreviousShortcuts();
var
  Group: String;
begin
  Group := ExpandConstant('{autoprograms}\{#PreviousName}');
  DeleteFile(Group + '\{#PreviousName}.lnk');
  RemoveDir(Group);
  DeleteFile(ExpandConstant('{group}\{#PreviousName}.lnk'));
  if WizardIsTaskSelected('desktopicon') then
    DeleteFile(ExpandConstant('{autodesktop}\{#PreviousName}.lnk'));
  RetargetShortcuts(ExpandConstant('{autodesktop}'));
  RetargetShortcuts(ExpandConstant('{userappdata}\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'));
end;

function TryBackupPayload(): Boolean;
begin
  Result := (SavedPayload <> '') or not DirExists(LivePayload);
  if not Result then begin
    Result := RenameFile(LivePayload, ExpandConstant('{app}\app.old'));
    if Result then
      SavedPayload := ExpandConstant('{app}\app.old');
  end;
end;

procedure BackupPayload();
var
  Attempt: Integer;
begin
  for Attempt := 1 to 100 do begin
    if TryBackupPayload() then
      Exit;
    Sleep(100);
  end;
  RaiseException('The application files are still in use. Close the application and try again.');
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Attempt: Integer;
begin
  if CurStep = ssInstall then begin
    // Older updaters wait for the installer log before exiting.
    for Attempt := 1 to 30 do begin
      if TryBackupPayload() then
        Break;
      Sleep(100);
    end;
  end else if CurStep = ssPostInstall then begin
    if SavedPayload <> '' then begin
      DelTree(SavedPayload, True, True, True);
      SavedPayload := '';
    end;
    ReplacePreviousShortcuts();
  end;
end;

procedure DeinitializeSetup();
begin
  if SavedPayload <> '' then begin
    DelTree(LivePayload, True, True, True);
    if not RenameFile(SavedPayload, LivePayload) then
      Log('The previous payload remains in app.old and must be restored before retrying.');
  end;
end;
