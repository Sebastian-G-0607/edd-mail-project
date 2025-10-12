unit Globals;

{$mode objfpc}{$H+}

interface

uses
    LinkedList, User, SparseMatrix, ListaDeListas, BST_Comunidades, LoginArray, Blockchain;

var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;
    BSTComunidades: TBSTree;
    loginTrack: TLoginArray;
    loginTime: TDateTime;
    EmailsBlockchain: TBlockChain;

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);
    New(relationsMatrix);
    relationsMatrix^ := TSparseMatrix.Create;
    BSTComunidades := TBSTree.Create;
    loginTrack := TLoginArray.Create;
    loginTime := 0;
    EmailsBlockchain := TBlockChain.Create;

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
    relationsMatrix^.Free;
    Dispose(relationsMatrix);
    BSTComunidades.Free;
    loginTrack.Free;
    EmailsBlockchain.Free;
end.

