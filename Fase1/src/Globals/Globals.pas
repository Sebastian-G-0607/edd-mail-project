unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList;

var
    usersList: PLinkedList;

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;

finalization
    usersList^.Free;
    Dispose(usersList);

end.
