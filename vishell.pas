unit vishell;

{$mode ObjFPC}{$H+}
{$linklib libvi.a}

interface

uses
  Classes, SysUtils, Shell;

type
  TViShellCommand = class(TShellCommand)
    constructor Create;
    function DoHelp(AShell:TShell;ASession:TShellSession):Boolean; override;
    function DoInfo(AShell:TShell;ASession:TShellSession):Boolean; override;
    function DoCommand(AShell:TShell;ASession:TShellSession;AParameters:TStrings):Boolean; override;
  end;

function ultibo_vi_read_key: LongInt; cdecl;
  public name 'ultibo_vi_read_key';

function ultibo_vi_write(Data: PByte; Length: LongWord): LongInt; cdecl;
  public name 'ultibo_vi_write';

function ultibo_vi_get_screen_size(Rows, Columns: PLongWord): LongInt; cdecl;
  public name 'ultibo_vi_get_screen_size';

(* Codex diagnostic function; not needed in release
function ultibo_vi_debug(Message: PAnsiChar): LongInt; cdecl;
  public name 'ultibo_vi_debug';
*)

var
  ViCommand : TViShellCommand;

implementation

uses
  services,
  platform,
  remoteshell,
  winsock2;

var
  Connection : TTelnetConnection;
  VICommandShell : TShell;
  Session : tshellsession;

function vi(Filename: PAnsiChar): LongInt; cdecl; external name 'vi';

function ultibo_vi_read_key: LongInt; cdecl;
var
  AChar : char;
begin
  if (VICommandShell <> nil) and (Connection <> nil) then
  begin
    if (TTelnetShell(VICommandShell).Listener <> nil) then
    begin
      TTelnetShell(VICommandShell).Listener.GetChar(TWinsock2TCPServerThread(Connection.Thread), AChar);

      Result := ord(AChar);
      if (AChar = #13) then
      begin
        // should be a LF - ignore.
        TTelnetShell(VICommandShell).listener.GetChar(TWinsock2TCPServerThread(Connection.Thread), AChar);
      end
    end
  end
  else
    Result := -1;
end;

function ultibo_vi_write(Data: PByte; Length: LongWord): LongInt; cdecl;
var
  i : integer;
  s : string;
  output : string;
begin
  Result := -1;
  if (Length = 0) or (Data = nil) then
    Exit;

  SetString(Output, PAnsiChar(Data), Length);
  VICommandShell.DoOutputEx(Session, Output, False);
  Result := 0;
end;

function ultibo_vi_get_screen_size(Rows, Columns: PLongWord): LongInt; cdecl;
begin
  if (Rows <> nil) then
    Rows^ := 24;
  if (Columns <> nil) then
    Columns^ := 80;

  Result := 0;
end;

(*
Codex diagnostic function; not needed in release.
function ultibo_vi_debug(Message: PAnsiChar): LongInt; cdecl;
  public name 'ultibo_vi_debug';
var
  outputmessage : string;
begin
  outputmessage := strpas(pchar(Message));
  loggingoutputex(0, 0, 'vitag', outputmessage);
end;
*)

constructor TViShellCommand.Create;
begin
  inherited Create;
  Name := 'VI';
  Flags := SHELL_COMMAND_FLAG_INFO or SHELL_COMMAND_FLAG_HELP;
end;


function TViShellCommand.DoHelp(AShell:TShell;ASession:TShellSession):Boolean;
begin
  AShell.DoOutput(ASession, 'Vi [<filename>] - open a file for editing.');
  AShell.DoOutput(ASession, '   <filename> is optional. Without, opens a blank file.');
  AShell.DoOutput(ASession, '   See pretty much any vi help on the internet for how to use');
  AShell.DoOutput(ASession, '   Ported from the original source at https://ex-vi.sourceforge.net/');

  Result := true;
end;

function TViShellCommand.DoInfo(AShell:TShell;ASession:TShellSession):Boolean;
begin
  AShell.DoOutput(ASession, 'Vi [<filename>] - open a file for editing.');
  AShell.DoOutput(ASession, '   Ported from the original source at https://ex-vi.sourceforge.net/');

  Result := true;
end;

function TViShellCommand.DoCommand(AShell:TShell;ASession:TShellSession;AParameters:TStrings):Boolean;
var
  CFileName: AnsiString;
  ResultCode: LongInt;
begin
  CFileName := AShell.ParameterIndex(0,AParameters);
  Connection := TTelnetConnection(ASession.Data);
  VICommandShell := AShell;
  Session := asession;

  ResultCode := vi(PAnsiChar(CFileName));

  Result := true;
end;

initialization

    ViCommand := TViShellCommand.Create;
    ShellRegisterCommand(ViCommand);

end.

