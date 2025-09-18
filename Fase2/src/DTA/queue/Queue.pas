unit Queue;

{$mode objfpc}{$H+}

interface

uses
    Email, Process, SysUtils, Classes, Forms, Controls, Graphics, Dialogs, StdCtrls;

type
    // list node definition
    PNode = ^TNode;
    TNode = record
        email: PEmail;
        next: PNode;
    end;

    // queue definition
    PQueue = ^TQueue;
    TQueue = class
    private
        head: PNode;
        rear: PNode;
        size: Integer;
    public
        constructor Create;
        procedure enqueue(mail: PEmail);
        function dequeue: PEmail;
        function isEmpty: Boolean;
        procedure graph(username: String);
        procedure sort();
        function toArray: PEmailArray;
    end;

implementation

{ TQueue }

constructor TQueue.Create;
begin
    Self.head := nil;
    Self.rear := nil;
    Self.size := 0;
end;

procedure TQueue.enqueue(mail: PEmail);
var
    newNode: PNode;
begin
    New(newNode);
    newNode^.email := mail;
    newNode^.next := nil;
    if Self.size = 0 then
    begin
        Self.head := newNode;
        Self.rear := newNode;
    end
    else
    begin
        Self.rear^.next := newNode;
        Self.rear := newNode;
    end;
    Self.size := Self.size + 1;
end;

function TQueue.dequeue(): PEmail;
var
    temp: PNode;
begin
    if Self.size > 0 then
    begin
        temp := Self.head;
        Self.head := Self.head^.next;
        Result := temp^.email;
        Dispose(temp);
        Self.size := Self.size - 1;        
        if Self.size = 0 then
            Self.rear := nil;
    end;
end;

function TQueue.isEmpty(): Boolean;
begin
    Result := Self.size = 0;
end;

procedure TQueue.sort();
var
    current: PNode;
    temp: PEmail;
    i: Integer;
begin
    if Self.size < 2 then
        Exit;

    for i := 0 to Self.size - 1 do
    begin
        current := Self.head;
        while (current <> nil) and (current^.next <> nil) do
        begin
            if current^.email^.getDate() > current^.next^.email^.getDate() then
            begin
                // Swap emails
                temp := current^.email;
                current^.email := current^.next^.email;
                current^.next^.email := temp;
                Continue;
            end;
            current := current^.next;
        end;
    end;
end;

function TQueue.toArray(): PEmailArray;
var
    current: PNode;
    emailList: PEmailArray;
    i: Integer;
begin
    Result := nil;
    if Self.size = 0 then
        Exit;

    // Create an array to hold the emails
    SetLength(emailList, Self.size);
    current := Self.head;
    i := 0;

    // Traverse the queue and add each email to the array
    while current <> nil do
    begin
        emailList[i] := current^.email;
        current := current^.next;
        i := i + 1;
    end;

    Result := emailList;
end;

procedure TQueue.graph(username: String);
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

    filePath := basePath + 'queue_scheduled.dot';
    svgFilePath := basePath + 'queue_scheduled.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph G {');
    Writeln(dotFile, '    rankdir=TB;');
    Writeln(dotFile, '    subgraph cluster_0 {');
    Writeln(dotFile, '        style=rounded;');
    Writeln(dotFile, '        color=black;');
    Writeln(dotFile, '        label="Queue";');
    Writeln(dotFile, '        node [shape=record, style=filled, fillcolor=lemonchiffon];');

    // defining nodes - using concatenation of strings
    actual := Self.head;
    while actual <> nil do
    begin
        nodeInfo := 'ID: ' + actual^.email^.getID() + '\n' +
                    'To: ' + actual^.email^.getRecipient() + '\n' +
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
    if FileExists(svgFilePath) then
    begin
        AProcess := TProcess.Create(nil);
        try
            AProcess.CommandLine := 'xdg-open ' + svgFilePath;
            AProcess.Options := []; // Sin poWaitOnExit
            AProcess.Execute;
        finally
            AProcess.Free;
        end;
    end
    else
    begin
        WriteLn('Error: SVG file was not generated: ');
    end;
end;

end.