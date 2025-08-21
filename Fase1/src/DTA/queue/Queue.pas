unit Queue;

{$mode objfpc}{$H+}

interface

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
        size: Integer;
    public
        constructor Create;
        procedure push(mail: PEmail);
        function pop: PEmail;
        procedure print;
    end;

implementation

{ TQueue }

constructor TQueue.Create;
begin
    Self.head := nil;
    Self.size := 0;
end;

procedure TQueue.Enqueue(const AValue: T);
var
    NewNode: PNode;
begin
    New(NewNode);
    NewNode^.Data := AValue;
    NewNode^.Next := nil;
    if FTail = nil then
        FHead := NewNode
    else
        FTail^.Next := NewNode;
    FTail := NewNode;
    Inc(FCount);
end;


function TQueue.IsEmpty: Boolean;
begin
    Result := FHead = nil;
end;

function TQueue.Count: Integer;
begin
    Result := FCount;
end;

end.