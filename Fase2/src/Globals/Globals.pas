unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList, User, SparseMatrix, ListaDeListas, BST_Comunidades;

var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;
    BSTComunidades: TBSTree;
implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);
    New(relationsMatrix);
    relationsMatrix^ := TSparseMatrix.Create;
    BSTComunidades := TBSTree.Create;

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
    relationsMatrix^.Free;
    Dispose(relationsMatrix);
    BSTComunidades.Free;
end.

