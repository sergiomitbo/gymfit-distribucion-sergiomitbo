; Script de Inno Setup para GymFit Manager
; Las rutas de [Files] son relativas a esta carpeta (distribucion).

#define MyAppName "GymFit Manager"
#define MyAppVersion "1.0"
#define MyAppPublisher "Sergio Mitchell Bocero"
#define MyAppExeName "GymFitManager.exe"

[Setup]
AppId={{E1B40486-B4F7-4A44-BCA8-15FF14A330AF}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
; Se instala en Program Files, pero el usuario puede cambiar la ruta
DefaultDirName={autopf}\{#MyAppName}
DisableDirPage=no
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
; Licencia que hay que aceptar para seguir
LicenseFile=licencia.txt
; Instalador generado
OutputDir=salida
OutputBaseFilename=GymFitManager-Setup-1.0
SetupIconFile=gymfit.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "GymFitManager.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "gymfit-manager.jar"; DestDir: "{app}"; Flags: ignoreversion
Source: "lib\*"; DestDir: "{app}\lib"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "jre\*"; DestDir: "{app}\jre"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
; Casilla "Ejecutar GymFit Manager" al terminar
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
