unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList, User;

var
    usersList: PLinkedList;
    currentUser: PUser;

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
end.

