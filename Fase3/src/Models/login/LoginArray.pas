unit LoginArray;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, fpjson, jsonparser, Process;

type

    TLoginObject = class
    private
        FUsername: string;
        FLogin: TDateTime;
        FLogout: TDateTime;
    public
        constructor Create; overload;
        constructor Create(const AUsername: string);
        procedure SetUser(AUsername: string);
        procedure SetLogin(ALogin: TDateTime);
        procedure SetLogout(ALogout: TDateTime);
        property Username: string read FUsername write FUsername;
        property Login: TDateTime read FLogin write FLogin;
        property Logout: TDateTime read FLogout write FLogout;
    end;

    TLoginsArray = array of TLoginObject;

    TLoginArray = class
	private
        FLogins: array of TLoginObject;
        function GetCount: Integer;
        function GetHighestIndex: Integer;
	public
        constructor Create;
        procedure AddLogin(const ALogin: TLoginObject);
        procedure PrintLogins;
        procedure ExportJson();
        procedure GenDot();
        property GetLength: Integer read GetCount;
        property GetHeight: Integer read GetHighestIndex;
        function GetLogins: TLoginsArray;
    end;

implementation

{ TLoginObject }

constructor TLoginObject.Create;
begin
    FUsername := '';
    FLogin := 0;
    FLogout := 0;
end;

constructor TLoginObject.Create(const AUsername: string);
begin
    FUsername := AUsername;
end;

procedure TLoginObject.SetUser(AUsername: string);
begin
    FUsername := AUsername;
end;

procedure TLoginObject.SetLogin(ALogin: TDateTime);
begin
    FLogin := ALogin;
end;

procedure TLoginObject.SetLogout(ALogout: TDateTime);
begin
    FLogout := ALogout;
end;

{ TLoginArray }

constructor TLoginArray.Create;
begin
    SetLength(FLogins, 0);
end;

function TLoginArray.GetCount: Integer;
begin
    Result := Length(FLogins);
end;

function TLoginArray.GetHighestIndex: Integer;
begin
    Result := High(FLogins);
end;

function TLoginArray.GetLogins: TLoginsArray;
begin
    Result := FLogins;
end;

procedure TLoginArray.AddLogin(const ALogin: TLoginObject);
begin
    SetLength(FLogins, Length(FLogins) + 1);
    FLogins[High(FLogins)] := ALogin;
end;

procedure TLoginArray.PrintLogins;
var
    i: Integer;
begin
    for i := 0 to High(FLogins) do
    begin
        WriteLn('Username: ', FLogins[i].Username);
        WriteLn('Login Time: ', DateTimeToStr(FLogins[i].Login));
        WriteLn('Logout Time: ', DateTimeToStr(FLogins[i].Logout));
        WriteLn('---------------------------');
    end;
end;

procedure TLoginArray.ExportJson();
var
    basePath: string;
    filePath: string;
    i: Integer;
    loginJsonArray: TJSONArray;
    currentLoginJson: TJSONObject;
    jsonString: TStringList;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
    loginJsonArray := TJSONArray.Create;
    try
        for i := 0 to High(FLogins) do
        begin
            currentLoginJson := TJSONObject.Create;
            currentLoginJson.Add('Username', FLogins[i].Username);
            currentLoginJson.Add('Login', DateTimeToStr(FLogins[i].Login));
            currentLoginJson.Add('Logout', DateTimeToStr(FLogins[i].Logout));
            loginJsonArray.Add(currentLoginJson);
        end;
        jsonString := TStringList.Create;
        jsonString.Text := loginJsonArray.FormatJSON([], 2);
        filePath := basePath + 'login-history.json';
        jsonString.SaveToFile(filePath);
        MessageDlg('Success', 'Login history exported to ' + filePath, mtInformation, [mbOK], 0);
    except
        on e: Exception do
            Writeln('Error exporting logins to JSON: ', e.Message);
    end;
end;

procedure TLoginArray.GenDot();
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    basePath: String;
    I: Integer;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'Login-history.dot';
    svgFilePath := basePath + 'Login-history.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph LoginHistory {');
    Writeln(dotFile, '    node [shape=plaintext];');
    Writeln(dotFile, '    tabla [');
    Writeln(dotFile, '        label = <');
    Writeln(dotFile, '            <TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" BGCOLOR="lightblue">');
    Writeln(dotFile, '                <TR><TD><B>Index</B></TD><TD><B>Username</B></TD><TD><B>Login Time</B></TD><TD><B>Logout Time</B></TD></TR>');

    // Definir nodos
    for I := 0 to High(FLogins) do
    begin
        Writeln(dotFile, Format('                <TR><TD>%d</TD><TD>%s</TD><TD>%s</TD><TD>%s</TD></TR>',
            [I,
            FLogins[I].Username,
            DateTimeToStr(FLogins[I].Login),
            DateTimeToStr(FLogins[I].Logout)]));
    end;

    Writeln(dotFile, '            </TABLE>');
    Writeln(dotFile, '        >');
    Writeln(dotFile, '    ];');
    Writeln(dotFile, '}'); // end of dot file
    CloseFile(dotFile);

    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'dot -Tsvg ' + filePath + ' -o ' + svgFilePath;
        AProcess.Options := [poWaitOnExit];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;

    // Open the generated SVG
    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'xdg-open ' + svgFilePath;
        AProcess.Options := [];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;
end;

end.