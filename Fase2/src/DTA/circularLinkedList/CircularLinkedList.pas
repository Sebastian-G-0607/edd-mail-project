unit CircularLinkedList;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, User, Process;

type
    // list node definition
    PNode = ^TNode;
    TNode = record
        user: PUser;
        next: PNode;
    end;

    // circular linked list definition
    PCircularLinkedList = ^TCircularLinkedList;
    TCircularLinkedList = class
    private
        head: PNode;
        tail: PNode;
        size: Integer;
    public
        constructor Create;
        procedure add(user: PUser);
        procedure remove(user: PUser);
        function includes(email: string): PUser;
        function includesUsername(username: string): PUser;
        function getFirst(): PUser;
        function getNext(current: PUser): PUser;
        function getPrevious(current: PUser): PUser;
        procedure graph(username: String);
        procedure print;
    end;

implementation

{ TCircularLinkedList }

constructor TCircularLinkedList.Create;
begin
    head := nil;
    tail := nil;
    size := 0;
end;

procedure TCircularLinkedList.add(user: PUser);
var
    newNode: PNode;
begin
    New(newNode);
    newNode^.user := user;
    newNode^.next := Self.head;
    if Self.size = 0 then
    begin
        Self.head := newNode;
        Self.tail := newNode;
        Self.tail^.next := Self.head;
        Self.size := Self.size + 1;
    end
    else if Self.size = 1 then
    begin
        Self.tail := newNode;
        Self.head^.next := newNode;
        Self.tail^.next := Self.head;
        Self.size := Self.size + 1;
    end
    else
    begin
        Self.tail^.next := newNode;
        Self.tail := newNode;
        Self.tail^.next := Self.head;
        Self.size := Self.size + 1;
    end;
end;

procedure TCircularLinkedList.remove(user: PUser);
var
    current: PNode;
    previous: PNode;
begin
    if Self.size = 0 then
        Exit;  
    current := Self.head;
    previous := Self.tail;
    repeat
        if current^.user = user then
        begin
            if Self.size = 1 then
            begin
                Dispose(current);
                Self.head := nil;
                Self.tail := nil;
                Self.size := 0;
                Exit;
            end
            else
            begin
                previous^.next := current^.next;
                if current = Self.head then
                    Self.head := current^.next;
                if current = Self.tail then
                    Self.tail := previous;
                Dispose(current);
                Self.size := Self.size - 1;
                Exit;
            end;
        end;
        previous := current;
        current := current^.next;
    until current = Self.head;
end;

function TCircularLinkedList.getFirst(): PUser;
begin
    if Self.head <> nil then
        Result := Self.head^.user
    else
        Result := nil;
end;

function TCircularLinkedList.getPrevious(current: PUser): PUser;
var
    currentNode: PNode;
    previousNode: PNode;
begin
    currentNode := Self.head^.next;
    previousNode := Self.head;
    if currentNode <> nil then
    begin
        repeat
            if currentNode^.user = current then
            begin
                Result := previousNode^.user;
                Exit;
            end;
            currentNode := currentNode^.next;
            previousNode := previousNode^.next;
        until (currentNode = Self.head);
        Result := previousNode^.user;
        Exit;
    end;
    Result := nil;
end;

function TCircularLinkedList.getNext(current: PUser): PUser;
var
    currentNode: PNode;
begin
    currentNode := Self.head;
    if currentNode <> nil then
    begin
        repeat
            if currentNode^.user = current then
            begin
                Result := currentNode^.next^.user;
                Exit;
            end;
            currentNode := currentNode^.next;
        until currentNode = Self.head;
    end;
    Result := nil;
end;

function TCircularLinkedList.includes(email: string): PUser;
var
    current: PNode;
begin
    current := Self.head;
    if current <> nil then
    begin
        repeat
            //if found
            if current^.user^.getEmail() = email then
            begin
                Result := current^.user;
                Exit;
            end;
            current := current^.next;
        until current = Self.head;
    end;
    //if does not exist
    Result := nil;
end;

function TCircularLinkedList.includesUsername(username: string): PUser;
var
    current: PNode;
begin
    current := Self.head;
    if current <> nil then
    begin
        repeat
            //if found
            if current^.user^.getUsername() = username then
            begin
                Result := current^.user;
                Exit;
            end;
            current := current^.next;
        until current = Self.head;
    end;
    //if does not exist
    Result := nil;
end;

procedure TCircularLinkedList.print;
var
    current: PNode;
begin
    current := Self.head;
    if current = nil then
    begin
        WriteLn('No contacts found.');
        Exit;
    end;
    while current <> Self.tail do
    begin
        // Print user information
        WriteLn('ID: ', current^.user^.getID());
        WriteLn('Name: ', current^.user^.getName());
        WriteLn('Email: ', current^.user^.getEmail());
        WriteLn('Username: ', current^.user^.getUsername());
        WriteLn('Password: ', current^.user^.getPassword());
        WriteLn('Number: ', current^.user^.getNumber());
        WriteLn('-----------------------');
        current := current^.next;
    end;
    // Print the tail node
    if Self.tail <> nil then
    begin
        WriteLn('ID: ', Self.tail^.user^.getID());
        WriteLn('Name: ', Self.tail^.user^.getName());
        WriteLn('Email: ', Self.tail^.user^.getEmail());
        WriteLn('Username: ', Self.tail^.user^.getUsername());
        WriteLn('Password: ', Self.tail^.user^.getPassword());
        WriteLn('Number: ', Self.tail^.user^.getNumber());
        WriteLn('-----------------------');
    end;
end;

procedure TCircularLinkedList.graph(username: String);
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
    i: Integer;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../' + username + '-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'circular_linked_list_contacts.dot';
    svgFilePath := basePath + 'circular_linked_list_contacts.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph G {');
    Writeln(dotFile, '    rankdir=LR;');
    Writeln(dotFile, '    label="Circular Linked List";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=record, style=filled, fillcolor=lemonchiffon];');

    // defining nodes using concatenation of strings
    actual := Self.head;
    if actual <> nil then
    begin
        repeat
            nodeInfo := 'ID: ' + IntToStr(actual^.user^.getID()) + '\n' +
                    'Name: ' + actual^.user^.getName() + '\n' +
                    'Username: ' + actual^.user^.getUsername() + '\n' +
                    'Email: ' + actual^.user^.getEmail() + '\n' +
                    'Phone number: ' + actual^.user^.getNumber();

            nodeName := 'node' + IntToStr(actual^.user^.getID());
            nodeStr := '    ' + nodeName + ' [label="{<prev> | <data> ' + nodeInfo + ' | <next>}"];';
            Writeln(dotFile, nodeStr);
            actual := actual^.next;
        until actual = Self.head;
    end;

    // define connections
    actual := Self.head;
    if actual <> nil then
    begin
        repeat
            nodeName := 'node' + IntToStr(actual^.user^.getID());
            // arrow to next node
            if actual^.next <> nil then
                Writeln(dotFile, '    ' + nodeName + ':next -> node' + IntToStr(actual^.next^.user^.getID()) + ':prev;');
            actual := actual^.next;
        until actual = Self.head;
    end;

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

end.
