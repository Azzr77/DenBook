[Setup]
AppName=DenBook
AppVersion=1.0.0
AppPublisher=Azztek Office Solutions
DefaultDirName={autopf}\DenBook
DefaultGroupName=DenBook
OutputDir=installer
OutputBaseFilename=DenBook_Setup
Compression=lzma
SolidCompression=yes

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\DenBook"; Filename: "{app}\denbook.exe"
Name: "{commondesktop}\DenBook"; Filename: "{app}\denbook.exe"

[Run]
Filename: "{app}\denbook.exe"; Description: "Launch DenBook"; Flags: nowait postinstall skipifsilent