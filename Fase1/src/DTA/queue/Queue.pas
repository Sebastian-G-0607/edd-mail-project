unit Queue;

{$mode objfpc}{$H+}

interface

uses
    Email;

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
        //procedure print;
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

end.