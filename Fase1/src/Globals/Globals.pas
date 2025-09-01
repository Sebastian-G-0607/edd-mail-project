unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList, User, SparseMatrix;

var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);
    New(relationsMatrix);
    relationsMatrix^ := TSparseMatrix.Create;

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
    relationsMatrix^.Free;
    Dispose(relationsMatrix);
end.

