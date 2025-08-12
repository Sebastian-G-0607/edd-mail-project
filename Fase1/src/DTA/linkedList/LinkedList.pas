unit LinkedList;

{$mode objfpc}{$H+}

interface

uses
	User;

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
        function Print: PUser;
    end;

implementation

{ TLinkedList }

constructor TLinkedList.Create;
var
    rootUser: PUser;
begin
    //begin the user
    New(rootUser);
    //user constructor
    rootUser^ := TUser.Create(Self.count, 'root', 'root', 'root@edd.com', 'root123', '12345678');
    //begin head and tail
    New(Self.head);
    New(Self.tail);
    //assign user to head and tail
    Self.head^.user := rootUser;
    Self.tail^.user := rootUser;
    //increment size
    Self.count := Self.count + 1;
end;

function TLinkedList.Print: PUser;
begin
    Print := Self.head^.user;
end;

end.
