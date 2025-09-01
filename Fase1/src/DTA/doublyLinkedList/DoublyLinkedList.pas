unit DoublyLinkedList;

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
        previous: PNode;
    end;

    // doubly linked list definition
    PDoublyLinkedList = ^TDoublyLinkedList;
    TDoublyLinkedList = class
    private
        head: PNode;
        tail: PNode;
        size: Integer;
    public
        constructor Create;
        procedure add(mail: PEmail);
        procedure remove(mail: PEmail);
        procedure graph(username: string);
        procedure sortAlphabetically;
        procedure print;
        function toList: PEmailArray;
    end;

implementation

{ TDoublyLinkedList }

constructor TDoublyLinkedList.Create;
begin
    Self.head := nil;
    Self.tail := nil;
    Self.size := 0;
end;

procedure TDoublyLinkedList.add(mail: PEmail);
var
    newNode: PNode;
begin
    New(newNode);
    //case: size 0
    if Self.size = 0 then
    begin
        //define node
        newNode^.email := mail;
        newNode^.previous := nil;
        newNode^.next := nil;
        //set head and tail
        Self.head := newNode;
        Self.tail := newNode;
        Self.size := Self.size + 1;
    end
    //case: size >= 1
    else
    begin
        //define node
        newNode^.email := mail;
        newNode^.previous := Self.tail;
        newNode^.next := nil;
        //set head and tail
        Self.tail^.next := newNode;
        Self.tail := newNode;
        Self.size := Self.size + 1;
    end;
end;

procedure TDoublyLinkedList.remove(mail: PEmail);
var
    current: PNode;
begin
    current := Self.head;
    while current <> nil do
    begin
        if mail = current^.email then
        begin
            if Self.size <> 1 then
            begin
                if current = Self.head then
                begin
                    Self.head := Self.head^.next;
                    Self.head^.previous := nil;
                end
                else if current = Self.tail then
                begin
                    Self.tail := Self.tail^.previous;
                    Self.tail^.next := nil;
                end
                else
                begin
                    current^.previous^.next := current^.next;
                    current^.next^.previous := current^.previous;
                end;
                // decrement size and free memory
                Self.size := Self.size - 1;
                Dispose(current);
            end
            else
            begin
                // case: only one element
                Dispose(current);
                Self.head := nil;
                Self.tail := nil;
                Self.size := 0;
            end;
        end;
        // move to next node
        current := current^.next;
    end;
end;

procedure TDoublyLinkedList.print();
var
    current: PNode;
begin
    current := Self.head;
    WriteLn('Printing received emails');
    while current <> nil do
    begin
        // Print email details
        WriteLn('ID: ', current^.email^.getID());
        Writeln('From: ', current^.email^.getSender());
        Writeln('To: ', current^.email^.getRecipient());
        Writeln('Subject: ', current^.email^.getSubject());
        Writeln('Message: ', current^.email^.getBody());
        Writeln('-----------------------');
        current := current^.next;
    end;
end;

function TDoublyLinkedList.toList: PEmailArray;
var
    current: PNode;
    emails: array of PEmail;
    idx: Integer;
begin
    SetLength(emails, Self.size);
    current := Self.head;
    idx := 0;
    while current <> nil do
    begin
        emails[idx] := current^.email;
        Inc(idx);
        current := current^.next;
    end;
    Result := emails;
end;

procedure TDoublyLinkedList.sortAlphabetically;
var
    current: PNode;
    i: Integer;
begin
    if Self.size = 1 then
        Exit;

    if Self.size = 2 then
    begin
        current := Self.head;
        // current email subject is greater than next email subject (z > a)
        if CompareText(current^.email^.getSubject(), current^.next^.email^.getSubject()) > 0 then
        begin
            Self.head := Self.tail;
            Self.tail := current;
            Self.head^.previous := nil;
            Self.head^.next := Self.tail;
            Self.tail^.previous := Self.head;
            Self.tail^.next := nil;
            Exit;        
        end;
    end
    else
    begin
        for i := 1 to Self.size do
        begin
            current := Self.head;
            while (current <> nil) do
            begin
                if current = Self.tail then
                    break;
                if current = Self.head then
                begin
                    //if we are swapping the head
                    if CompareText(current^.email^.getSubject(), current^.next^.email^.getSubject()) < 0 then
                    begin
                        //swap pointers:
                        Self.head := Self.head^.next;
                        Self.head^.previous := nil;
                        current^.next := Self.head^.next;
                        Self.head^.next := current; 
                        current^.previous := Self.head;
                        current^.next^.previous := current;          
                        Continue;      
                    end;
                end
                //if we are swapping the tail
                else if current^.next = Self.tail then
                begin
                    if CompareText(current^.email^.getSubject(), current^.next^.email^.getSubject()) < 0 then
                    begin
                        //swap pointers:
                        Self.tail := current;
                        current^.previous^.next := current^.next;
                        current^.next^.previous := current^.previous;
                        current^.next^.next := current;
                        current^.previous := current^.next;
                        current^.next := nil;
                        Continue;
                    end;
                end
                //we are swapping internal nodes
                else
                begin
                    if CompareText(current^.email^.getSubject(), current^.next^.email^.getSubject()) < 0 then
                    begin
                        //swap pointers:
                        current^.previous^.next := current^.next;
                        current^.next^.previous := current^.previous;
                        current^.next^.next^.previous := current;
                        current^.previous := current^.next;
                        current^.next := current^.next^.next;
                        current^.previous^.next := current;
                        Continue;
                    end;
                end;
                current := current^.next;
            end;
        end;
    end;
end;

procedure TDoublyLinkedList.graph(username: string);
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

    filePath := basePath + 'doubly_linked_list_inbox.dot';
    svgFilePath := basePath + 'doubly_linked_list_inbox.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph G {');
    Writeln(dotFile, '    rankdir=LR;');
    Writeln(dotFile, '    label="Doubly Linked List";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=record, style=filled, fillcolor=lemonchiffon];');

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
        nodeStr := '    ' + nodeName + ' [label="{<prev> | <data> ' + nodeInfo + ' | <next>}"];';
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
            Writeln(dotFile, '    ' + nodeName + ':next -> node' + actual^.next^.email^.getID() + ':prev;');
        // arrow to previous node
        if actual^.previous <> nil then
            Writeln(dotFile, '    ' + nodeName + ':prev -> node' + actual^.previous^.email^.getID() + ':next;');
        actual := actual^.next;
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
