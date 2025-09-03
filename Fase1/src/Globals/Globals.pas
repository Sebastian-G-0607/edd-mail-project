unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList, User, SparseMatrix, ListaDeListas;

var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;
    listaComunidades: PListaDeListas;

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);
    New(relationsMatrix);
    relationsMatrix^ := TSparseMatrix.Create;
    New(listaComunidades);
    listaComunidades^ := TListaDeListas.Create;

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
    relationsMatrix^.Free;
    Dispose(relationsMatrix);
    listaComunidades^.Free;
    Dispose(listaComunidades);
end.

