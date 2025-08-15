unit LinkedList;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, User;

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
        function includesID(id: Integer): Boolean;
        function checkPassword(pass: String): PUser;
        procedure append(user: PUser);
        procedure print;
    end;

implementation

{ TLinkedList }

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
    WriteLn('Printing info');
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

procedure TLinkedList.append(user: PUser);
var
    newNode: PNode;

begin
    //if email is already in use
    if Self.includes(user^.getEmail()) <> nil then
    begin
        MessageDlg('Error: User already exists', 'The user with the email ' + user^.getEmail() + ' already exists in the system.', mtError, [mbOK], 0);
        Exit;
    end;
    //if ID is already in use
    if Self.includesID(user^.getID()) then
    begin
        MessageDlg('Error: User ID already exists', 'The user with the ID ' + IntToStr(user^.getID()) + ' already exists in the system.', mtError, [mbOK], 0);
        Exit;
    end;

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
    end;
end;

end.
