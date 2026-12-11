#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif

#define PayloadDir "..\..\windows-package"
#define OutputDir "..\..\dist"

[Setup]
AppId={{D7188FB0-2743-4E4C-9C9A-4319F759D5A2}
AppName=ClientProxy Tunnel Client
AppVersion={#MyAppVersion}
AppPublisher=ClientProxy.io
AppPublisherURL=https://clientproxy.io
AppSupportURL=https://clientproxy.io/docs
AppUpdatesURL=https://clientproxy.io/download
DefaultDirName={autopf}\clientproxy\tunnel-client
DefaultGroupName=ClientProxy Tunnel Client
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
OutputDir={#OutputDir}
OutputBaseFilename=tunnel-client-windows-{#MyAppVersion}
UninstallDisplayName=ClientProxy Tunnel Client
UninstallDisplayVersion={#MyAppVersion}
UninstallDisplayIcon={app}\tunnel-client.exe
SetupLogging=yes
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany=ClientProxy.io
VersionInfoDescription=ClientProxy Tunnel Client installer
VersionInfoProductName=ClientProxy Tunnel Client

[Files]
Source: "{#PayloadDir}\tunnel-client.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\tunnel-client-svc.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\tunnel-client-svc.xml"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\install.ps1"; DestDir: "{app}"; DestName: "install.ps1"; Flags: ignoreversion
Source: "{#PayloadDir}\uninstall.ps1"; DestDir: "{app}"; DestName: "uninstall.ps1"; Flags: ignoreversion
Source: "{#PayloadDir}\README.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\ClientProxy\Tunnel Client setup instructions"; Filename: "{app}\README.txt"; WorkingDir: "{app}"

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install.ps1"""; StatusMsg: "Registering the ClientProxy Tunnel Client service..."; Flags: runhidden waituntilterminated

[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\uninstall.ps1"" -Silent -RemoveConfig"; RunOnceId: "RemoveClientProxyTunnelClientService"; Flags: runhidden waituntilterminated

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
  ServiceExe: String;
begin
  Result := '';
  ServiceExe := ExpandConstant('{app}\tunnel-client-svc.exe');
  if FileExists(ServiceExe) then begin
    if Exec(ExpandConstant('{sys}\sc.exe'), 'query tunnel-client', '', SW_HIDE,
      ewWaitUntilTerminated, ResultCode) and (ResultCode = 0) then begin
      Exec(ServiceExe, 'stop', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      if not Exec(ServiceExe, 'uninstall', '', SW_HIDE, ewWaitUntilTerminated,
        ResultCode) or (ResultCode <> 0) then
        Result := 'The existing tunnel-client service could not be removed. Close any running client processes and try again.';
    end;
  end;
end;
