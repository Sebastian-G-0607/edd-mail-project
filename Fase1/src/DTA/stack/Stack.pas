unit Stack;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Email, Process;

type
    // list node definition
    PNode = ^TNode;
    TNode = record
        email: PEmail;
        next: PNode;
    end;

    // Stack definition
    PStack = ^TStack;
    TStack = class
    private
        head: PNode;
        rear: PNode;
        size: Integer;
    public
        constructor Create;
        procedure push(mail: PEmail);
        function pop: PEmail;
        procedure empty;
        procedure graph(username: String);
        function toArray: PEmailArray;
        // procedure print;
    end;

implementation

{ TStack }

constructor TStack.Create;
begin
    Self.head := nil;
    Self.rear := nil;
    Self.size := 0;
end;

procedure TStack.push(mail: PEmail);
var
    NewNode: PNode;
begin
    New(NewNode);
    NewNode^.email := mail;
    NewNode^.next := Self.head;
    if Self.size = 0 then
        Self.rear := NewNode;
    Self.head := NewNode;
    Self.size := Self.size + 1;
end;

function TStack.pop: PEmail;
var
    current: PNode;
begin
    Result := nil;
    current := Self.head;
    if Self.size <> 1 then
    begin
        if current <> nil then
        begin
            Result := current^.email;
            Self.head := Self.head^.next;
            Dispose(current);
            Self.size := Self.size - 1;
        end;
        Exit;
    end
    else
    begin
        Result := Self.head^.email;
        Self.head := nil;
        Self.rear := nil;
        Dispose(current);
        Self.size := Self.size - 1;
        Exit;
    end;
end;

function TStack.toArray: PEmailArray;
var
    current: PNode;
    emails: array of PEmail;
    idx: Integer;
begin
    current := Self.head;
    if current <> nil then
    begin
        SetLength(emails, Self.size);
        idx := 0;
        while current <> nil do
        begin
            emails[idx] := current^.email;
            current := current^.next;
            idx := idx + 1;
        end;
        WriteLn('Printing the size of the trash array: ', Length(emails));
        Result := emails;
        Exit;
    end;
end;

procedure TStack.graph(username: String);
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    actual: PNode;
    nodeStr: String;
    basePath: String;
    nodeName: String;
    nodeInfo: String;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../' + username + '-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'stack_trash.dot';
    svgFilePath := basePath + 'stack_trash.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph G {');
    Writeln(dotFile, '    rankdir=TB;');
    Writeln(dotFile, '    subgraph cluster_0 {');
    Writeln(dotFile, '        style=rounded;');
    Writeln(dotFile, '        color=black;');
    Writeln(dotFile, '        label="Stack";');
    Writeln(dotFile, '        node [shape=record, style=filled, fillcolor=lemonchiffon];');

    // defining nodes - using concatenation of strings
    actual := Self.head;
    while actual <> nil do
    begin
        nodeInfo := 'ID: ' + actual^.email^.getID() + '\n' +
                    'From: ' + actual^.email^.getSender() + '\n' +
                    'State: ' + actual^.email^.getState() + '\n' +
                    'Scheduled: ' + actual^.email^.getScheduled() + '\n' +
                    'Subject: ' + actual^.email^.getSubject() + '\n' +
                    'Date: ' + DateTimeToStr(actual^.email^.getDate()) + '\n' +
                    'Body: ' + actual^.email^.getBody();
        nodeName := 'node' + actual^.email^.getID();
        nodeStr := '        ' + nodeName + ' [label="' + nodeInfo + '"];';
        Writeln(dotFile, nodeStr);
        actual := actual^.next;
    end;

    // define connections
    actual := Self.head;
    while actual <> nil do
    begin
        nodeName := 'node' + actual^.email^.getID();
        // arrow to next node
        if actual^.next <> nil then
            Writeln(dotFile, '        ' + nodeName + ' -> node' + actual^.next^.email^.getID() + ';');
        actual := actual^.next;
    end;

    Writeln(dotFile, '    }');
    Writeln(dotFile, '}');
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

procedure TStack.empty;
var
    current: PNode;
begin
    current := Self.head;
    while current <> nil do
    begin
        Self.pop;
        current := Self.head;
    end;
end;

end.