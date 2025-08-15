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
        Self.size := Self.size + 1;
    end
    else if Self.size = 1 then
    begin
        Self.tail := newNode;
        Self.head^.next := newNode;
        Self.size := Self.size + 1;
    end
    else
    begin
        Self.tail^.next := newNode;
        Self.tail := newNode;
        Self.size := Self.size + 1;
    end;
end;

procedure TCircularLinkedList.print;
var
    current: PNode;
begin
    current := head;
    WriteLn('Printing contacts:');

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
