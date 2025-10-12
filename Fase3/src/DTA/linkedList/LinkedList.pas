unit LinkedList;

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

    // simply linked list definition
    PLinkedList = ^TLinkedList;
    TLinkedList = class
    private
        head: PNode;
        tail: PNode;
        count: Integer;
    public
        constructor Create;
        function includes(email: String): PUser;
        function includesUsername(_username: String): PUser;
        function includesID(id: Integer): Boolean;
        function checkPassword(pass: String): PUser;
        function append(user: PUser): Boolean;
        procedure print;
        procedure graph;
    end;

implementation

{ TLinkedList }

procedure TLinkedList.graph;
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    actual: PNode;
    nodeStr: String;
    basePath: String;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'linked_list.dot';
    svgFilePath := basePath + 'linked_list.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn(dotFile, 'digraph LinkedList {');
    WriteLn(dotFile, '  rankdir=LR;');
    WriteLn(dotFile, '  labelloc="t";');
    WriteLn(dotFile, '  label="Linked List";');
    WriteLn(dotFile, '  node [shape=box, style=filled, fillcolor=lightblue];');

    actual := Self.head;
    while actual <> nil do
    begin
        nodeStr := '  node' + IntToStr(actual^.user^.getID()) + ' [label="ID: ' + IntToStr(actual^.user^.getID()) + '\n' +
                'Name: ' + actual^.user^.getName() + '\n' +
                'Username: ' + actual^.user^.getUsername() + '\n' +
                'Email: ' + actual^.user^.getEmail() + '\n' +
                'Phone number: ' + actual^.user^.getNumber() + '"];';
        WriteLn(dotFile, nodeStr);
        actual := actual^.next;
    end;

    actual := Self.head;
    while actual <> nil do
    begin
        if actual^.next <> nil then
        begin
        WriteLn(dotFile, '  node' + IntToStr(actual^.user^.getID()) + ' -> node' + IntToStr(actual^.next^.user^.getID()) + ';');
        end;
        actual := actual^.next;
    end;

    WriteLn(dotFile, '}');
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

constructor TLinkedList.Create;
var
    rootUser: PUser;
begin
    Self.count := 0;
    //begin the user
    New(rootUser);
    //user constructor
    rootUser^ := TUser.Create('root', 'root', 'root@edd.com', 'root123', '12345678');
    rootUser^.setId(Self.count);
    //begin head and tail
    New(Self.head);
    New(Self.tail);
    //assign user to head and tail
    Self.head^.user := rootUser;
    Self.tail^.user := rootUser;

    Self.head^.next := nil;
    Self.tail^.next := nil;
    //increment size
    Self.count := Self.count + 1;
end;

procedure TLinkedList.print;
var
    actual: PNode;
begin
    actual := Self.head;
    while actual <> nil do
    begin
        // Print user information
        WriteLn('ID: ', actual^.user^.getID());
        WriteLn('Name: ', actual^.user^.getName());
        WriteLn('Email: ', actual^.user^.getEmail());
        WriteLn('Username: ', actual^.user^.getUsername());
        WriteLn('Password: ', actual^.user^.getPassword());
        WriteLn('Number: ', actual^.user^.getNumber());
        WriteLn('-----------------------');
        actual := actual^.next;
    end;
end;

function TLinkedList.includes(email: String): PUser;
var
    actual: PNode;
begin
    actual := Self.head;
    while actual <> nil do
    begin
        if (actual^.user^.getEmail() = email) then
        begin
            Result := actual^.user;
            Exit;
        end;
        actual := actual^.next;
    end;
    Result := nil;
    Exit;
end;

function TLinkedList.includesUsername(_username: String): PUser;
var
    actual: PNode;
begin
    actual := Self.head;
    while actual <> nil do
    begin
        if (actual^.user^.getUsername() = _username) then
        begin
            Result := actual^.user;
            Exit;
        end;
        actual := actual^.next;
    end;
    Result := nil;
    Exit;
end;


function TLinkedList.checkPassword(pass: String): PUser;
var 
    actual: PNode;
begin
    Result := nil; // Default result if no user found
    actual := Self.head;
    while actual <> nil do
    begin
        if (actual^.user^.getPassword() = pass) then
        begin
            Result := actual^.user; // Return the user with the matching password
            Exit;
        end;
        actual := actual^.next;
    end;
end;

function TLinkedList.includesID(id: Integer): Boolean;
var
    actual: PNode;
begin
    actual := Self.head;
    while actual <> nil do
    begin
        if (actual^.user^.getID() = id) then
        begin
            Result := True;
            Exit;
        end;
        actual := actual^.next;
    end;
    Result := False;
    Exit;
end;

function TLinkedList.append(user: PUser): Boolean;
var
    newNode: PNode;

begin
    Result := False; // Default result
    //if email is already in use
    if Self.includes(user^.getEmail()) <> nil then
        Exit;

    //if ID is already in use
    if Self.includesID(user^.getID()) then
        Exit;

    //initialize node
    New(newNode);
    if Self.count = 1 then
    begin
        //set user ID
        if user^.getID() = -1 then //if user does not have an ID
            user^.setId(Self.count);
        // assign the new user
        newNode^.user := user;
        newNode^.next := nil;
        // insert next element
        Self.tail^.next := newNode;
        Self.tail := newNode;

        Self.head^.next := Self.tail;

        //increment count
        if user^.getID() > Self.count then
            Self.count := user^.getID() + 1
        else
            Self.count := Self.count + 1;
        Result := True;
    end
    else
    begin
        //set user ID
        if user^.getID() = -1 then //if user does not have an ID
            user^.setId(Self.count);
        // assign the new user
        newNode^.user := user;
        newNode^.next := nil;
        // insert next element
        Self.tail^.next := newNode;
        Self.tail := newNode;
        //increment count
        if user^.getID() > Self.count then
            Self.count := user^.getID() + 1
        else
            Self.count := Self.count + 1;
        Result := True;
    end;
end;

end.
