unit Stack;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Email;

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
    NewNode^.next := nil;

    if Self.size = 0 then
    begin
        Self.head := NewNode;
        Self.rear := NewNode;
    end
    else
    begin
        Self.head^.next := NewNode;
        Self.head := NewNode;
    end;
    Self.size := Self.size + 1;
end;

function TStack.pop: PEmail;
var
    current: PNode;
begin
    current := Self.rear;
    if Self.size <> 1 then
    begin
        if current <> nil then
        begin
            while current <> nil do
            begin
                if current^.next = Self.head then
                begin
                    Result := Self.head^.email;
                    Self.head := current;
                    current := current^.next;
                    Self.head^.next := nil;
                    Dispose(current);
                    Self.size := Self.size - 1;
                    Exit;                  
                end;
                //move to next node
                current := current^.next;
            end;
        end;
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
    current := Self.rear;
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