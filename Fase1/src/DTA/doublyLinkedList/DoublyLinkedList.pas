unit DoublyLinkedList;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Email;

type
    // list node definition
    PNode = ^TNode;
    TNode = record
        email: PEmail;
        next: PNode;
        previous: PNode;
    end;

    // simply linked list definition
    PDoublyLinkedList = ^TDoublyLinkedList;
    TDoublyLinkedList = class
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

{ TDoublyLinkedList }

constructor TDoublyLinkedList.Create;
begin
    Self.head := nil;
    Self.tail := nil;
    Self.size := 0;
end;

procedure add(mail: Email);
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
    end;
    //case: size 1
    else if Self.size = 1 then
    begin
        //define node
        newNode^.email := mail;
        newNode^.previous := Self.head;
        newNode^.next := nil;
        //set head and tail
        Self.head^.next := newNode;
        Self.tail := newNode;
    end
    else
    begin
        
    end;

    //case: size > 1
end;

end.
