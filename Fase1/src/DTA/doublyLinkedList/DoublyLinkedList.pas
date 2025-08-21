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
        procedure add(mail: PEmail);
        procedure remove(mail: PEmail);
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

end.
