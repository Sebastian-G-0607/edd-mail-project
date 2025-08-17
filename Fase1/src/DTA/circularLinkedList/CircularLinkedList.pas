unit CircularLinkedList;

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
    PCircularLinkedList = ^TCircularLinkedList;
    TCircularLinkedList = class
    private
        head: PNode;
        tail: PNode;
        size: Integer;
    public
        constructor Create;
        procedure add(user: PUser);
        function includes(email: string): PUser;
        function getFirst(): PUser;
        function getNext(current: PUser): PUser;
        function getPrevious(current: PUser): PUser;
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

procedure TCircularLinkedList.print;
var
    current: PNode;
begin
    current := Self.head;
    WriteLn('Printing contacts:');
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

end.
