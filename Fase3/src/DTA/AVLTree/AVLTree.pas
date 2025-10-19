unit AVLTree;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Process, Controls, StdCtrls, Draft, Forms, Graphics, Dialogs;

type
    TNode = class
    private
        Draft: TDraft;
        Left, Right: TNode;
        Height: Integer;
    public
        constructor Create(ADraft: TDraft);
        function GetInfo(): String;
        function GetDraft(): TDraft;
    end;

    TArrayOfDrafts = array of TDraft;

    TAVLTree = class
        Root: TNode;
        NumberOfNodes: Integer;

        constructor Create;

        procedure Add(ADraft: TDraft); overload;
        procedure Add(ADraft: TDraft; var tmp: TNode); overload;

        procedure Delete(AValue: Integer); overload;
        procedure Delete(AValue: Integer; var tmp: TNode); overload;

        function GetDraft(AValue: Integer): TDraft;

        function HeightOf(Node: TNode): Integer;
        function Max(A, B: Integer): Integer;

        function SRL(Node: TNode): TNode;
        function SRR(Node: TNode): TNode;
        function DRL(Node: TNode): TNode;
        function DRR(Node: TNode): TNode;

        function FindLeftmostRightChild(Node: TNode): TNode;
        function FindRightmostLeftChild(Node: TNode): TNode;
        function IsLeaf(Node: TNode): Boolean;

        function Preorder(): TArrayOfDrafts;
        function Inorder(): TArrayOfDrafts;
        function Postorder(): TArrayOfDrafts;

        procedure Preorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts); overload;
        procedure Inorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts); overload;
        procedure Postorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts); overload;

        procedure Levelorder(Node: TNode);
        procedure GenDot(username: String); overload;
        procedure GenDot(var Node: TNode; var dotStr: TextFile); overload;

        function Magic(Node: TNode): Integer;
    end;

implementation

{ TNode }

constructor TNode.Create(ADraft: TDraft);
begin
    Draft := ADraft;
    Left := nil;
    Right := nil;
    Height := 0;
end;

function TNode.GetInfo(): String;
begin
    Result := Self.Draft.toString();
end;

function TNode.GetDraft(): TDraft;
begin
    Result := Self.Draft;
end;

{ TAVLTree }

constructor TAVLTree.Create;
begin
    Root := nil;
    NumberOfNodes := 0;
end;

procedure TAVLTree.Add(ADraft: TDraft);
begin
    if Root <> nil then
    begin
        Add(ADraft, Root);
        NumberOfNodes := NumberOfNodes + 1;
    end
    else
    begin
        Root := TNode.Create(ADraft);
        NumberOfNodes := NumberOfNodes + 1;
    end;
end;

procedure TAVLTree.Add(ADraft: TDraft; var tmp: TNode);
var
    d, i, m: Integer;
begin
    if tmp = nil then
        tmp := TNode.Create(ADraft)
    else if ADraft.getID() < tmp.Draft.getID() then
    begin
        Add(ADraft, tmp.Left);
        if (HeightOf(tmp.Left) - HeightOf(tmp.Right)) = 2 then
        begin
            if ADraft.getID() < tmp.Left.Draft.getID() then
                tmp := SRR(tmp)
            else
                tmp := DRR(tmp);
        end;
    end
    else if ADraft.getID() > tmp.Draft.getID() then
    begin
        Add(ADraft, tmp.Right);
        if (HeightOf(tmp.Right) - HeightOf(tmp.Left)) = 2 then
        begin
            if ADraft.getID() > tmp.Right.Draft.getID() then
                tmp := SRL(tmp)
            else
                tmp := DRL(tmp);
        end;
    end;

    d := HeightOf(tmp.Right);
    i := HeightOf(tmp.Left);
    m := Max(d, i);
    tmp.Height := m + 1;
end;

procedure TAVLTree.Delete(AValue: Integer);
begin
    if Root <> nil then
        Delete(AValue, Root);
end;

procedure TAVLTree.Delete(AValue: Integer; var tmp: TNode);
var
    replacementNode: TNode;
    tempValue: TDraft;
    d, i, m: Integer;
begin
    if tmp = nil then
        Exit; // Nodo no encontrado

    if AValue < tmp.Draft.getID() then
    begin
        Delete(AValue, tmp.Left);
    end
    else if AValue > tmp.Draft.getID() then
    begin
        Delete(AValue, tmp.Right);
    end
    else
    begin
        // Nodo encontrado, aplicar algoritmo de eliminación
        if IsLeaf(tmp) then
        begin
            // Caso 1: Es hoja, eliminar directamente
            tmp.Draft := nil;
            tmp.Draft.Free;
            tmp.Free;
            tmp := nil;
            Self.NumberOfNodes := Self.NumberOfNodes - 1;
            Exit;
        end
        else
        begin
            // Caso 2: No es hoja, buscar el nodo más a la derecha del subárbol izquierdo
            if tmp.Left <> nil then
            begin
                Writeln('No es hoja, buscando reemplazo en subárbol izquierdo');
                replacementNode := FindRightmostLeftChild(tmp.Left);

                // si el nodo no tiene hijo izquierdo, simplemente reemplazar
                if replacementNode.Left = nil then
                begin
                    WriteLn('El nodo de reemplazo no tiene hijo izquierdo');
                    // Intercambiar valores
                    tempValue := tmp.Draft;
                    tmp.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;

                    // Eliminar el nodo que ahora contiene el valor original
                    Delete(tempValue.getID(), tmp.Left);
                end
                // si tiene hijo izquierdo, se debe hacer ese intercambio también
                else
                begin
                    WriteLn('El nodo de reemplazo tiene hijo izquierdo');
                    // Intercambiar valores
                    tempValue := tmp.Draft;
                    tmp.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;

                    tempValue := replacementNode.Left.Draft;
                    replacementNode.Left.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;
                    // Eliminar el nodo que ahora contiene el valor original
                    Delete(AValue, replacementNode.Left);
                end;
            end
            else
            begin
                Writeln('No es hoja, buscando reemplazo en subárbol derecho');
                // Solo tiene hijo derecho, buscar el nodo más a la izquierda del subárbol derecho
                replacementNode := FindLeftmostRightChild(tmp.Right);

                if replacementNode.Right = nil then
                begin
                    WriteLn('El nodo de reemplazo no tiene hijo derecho');
                    // Intercambiar valores
                    tempValue := tmp.Draft;
                    tmp.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;

                    // Eliminar el nodo que ahora contiene el valor original
                    Delete(tempValue.getID(), tmp.Right);
                end
                else
                begin
                    WriteLn('El nodo de reemplazo tiene hijo derecho');
                    // Intercambiar valores
                    tempValue := tmp.Draft;
                    tmp.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;

                    tempValue := replacementNode.Right.Draft;
                    replacementNode.Right.Draft := replacementNode.Draft;
                    replacementNode.Draft := tempValue;

                    // Eliminar el nodo que ahora contiene el valor original
                    Delete(AValue, replacementNode.Right);
                end;
            end;
        end;
    end;

    // Recalcular altura y rebalancear después de la eliminación
    if tmp <> nil then
    begin
        d := HeightOf(tmp.Right);
        i := HeightOf(tmp.Left);
        m := Max(d, i);
        tmp.Height := m + 1;

        // Verificar balance y aplicar rotaciones si es necesario
        if (HeightOf(tmp.Left) - HeightOf(tmp.Right)) = 2 then
        begin
            if HeightOf(tmp.Left.Left) > HeightOf(tmp.Left.Right) then
                tmp := SRR(tmp)
            else
                tmp := DRR(tmp);
        end
        else if (HeightOf(tmp.Right) - HeightOf(tmp.Left)) = 2 then
        begin
            if HeightOf(tmp.Right.Right) > HeightOf(tmp.Right.Left) then
                tmp := SRL(tmp)
            else
                tmp := DRL(tmp);
        end;
    end;
end;

function TAVLTree.GetDraft(AValue: Integer): TDraft;
var
    currentNode: TNode;
begin
    currentNode := Root;
    while currentNode <> nil do
    begin
        if AValue = currentNode.Draft.getID() then
        begin
            Result := currentNode.Draft;
            Exit;
        end
        else if AValue < currentNode.Draft.getID() then
            currentNode := currentNode.Left
        else
            currentNode := currentNode.Right;
    end;
    Result := nil;
end;

function TAVLTree.FindRightmostLeftChild(Node: TNode): TNode;
begin
    Result := Node;
    while Result.Right <> nil do
        Result := Result.Right;
end;

function TAVLTree.FindLeftmostRightChild(Node: TNode): TNode;
begin
    Result := Node;
    while Result.Left <> nil do
        Result := Result.Left;
end;

function TAVLTree.IsLeaf(Node: TNode): Boolean;
begin
    Result := (Node <> nil) and (HeightOf(Node) = 0);
end;


function TAVLTree.HeightOf(Node: TNode): Integer;
begin
    if Node = nil then
        Exit(-1)
    else
        Exit(Node.Height);
end;

function TAVLTree.Max(A, B: Integer): Integer;
begin
    if A > B then
        Exit(A)
    else
        Exit(B);
end;

{
     --- CASE SRR ---                           
            z
           / \
          T1  y
             / \
            T2  x
               / \
              T3  T4

     --- CUANDO SE INSERTA SE VE ASÍ ---
            z
           /
          y
         /
        x
}

function TAVLTree.SRR(Node: TNode): TNode;
var
    Temp: TNode;
begin
    Temp := Node.Left;
    Node.Left := Temp.Right;
    Temp.Right := Node;

    Node.Height := Max(HeightOf(Node.Left), HeightOf(Node.Right)) + 1;
    Temp.Height := Max(HeightOf(Temp.Left), Node.Height) + 1;

    Result := Temp;
end;

{
     --- CASE SRL ---
            z
           / \
          y   T4
         / \
        x   T3
       / \
      T1  T2
}

function TAVLTree.SRL(Node: TNode): TNode;
var
    Temp: TNode;
begin
    Temp := Node.Right;
    Node.Right := Temp.Left;
    Temp.Left := Node;

    Node.Height := Max(HeightOf(Node.Left), HeightOf(Node.Right)) + 1;
    Temp.Height := Max(HeightOf(Temp.Right), Node.Height) + 1;

    Result := Temp;
end;

{
     --- CASE DRR ---
            z
           / \
          T1  y
             / \
            x   T4
           / \
          T2  T3
}

function TAVLTree.DRR(Node: TNode): TNode;
begin
    Node.Left := SRL(Node.Left);
    Result := SRR(Node);
end;

{
     --- CASE DRL ---
            z
           / \
          y   T4
         / \
        T1  x
           / \
          T2  T3
}

function TAVLTree.DRL(Node: TNode): TNode;
begin
    Node.Right := SRR(Node.Right);
    Result := SRL(Node);
end;

function TAVLTree.Preorder(): TArrayOfDrafts;
var
    PreorderArray: TArrayOfDrafts;
    i: Integer;
begin
    if Self.NumberOfNodes = 0 then Exit(nil);

    i := 0;
    SetLength(PreorderArray, NumberOfNodes);
    Preorder(Root, i, PreorderArray);
    Result := PreorderArray;
end;

procedure TAVLTree.Preorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts);
begin
    if Node <> nil then
    begin
        nd[idx] := Node.getDraft();
        Inc(idx);

        Preorder(Node.Left, idx, nd);
        Preorder(Node.Right, idx, nd);
    end;
end;

function TAVLTree.Inorder(): TArrayOfDrafts;
var
    InorderArray: TArrayOfDrafts;
    i: Integer;
begin
    if Self.NumberOfNodes = 0 then Exit(nil);

    i := 0;
    SetLength(InorderArray, NumberOfNodes);
    Inorder(Root, i, InorderArray);
    Result := InorderArray;
end;

procedure TAVLTree.Inorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts);
begin
    if Node <> nil then
    begin
        Inorder(Node.Left, idx, nd);

        nd[idx] := Node.getDraft();
        Inc(idx);

        Inorder(Node.Right, idx, nd);
    end;
end;

function TAVLTree.Postorder(): TArrayOfDrafts;
var
    PostorderArray: TArrayOfDrafts;
    i: Integer;
begin
    if Self.NumberOfNodes = 0 then Exit(nil);

    i := 0;
    SetLength(PostorderArray, NumberOfNodes);
    Postorder(Root, i, PostorderArray);
    Result := PostorderArray;
end;

procedure TAVLTree.Postorder(Node: TNode; var idx: Integer; var nd: TArrayOfDrafts);
begin
    if Node <> nil then
    begin
        Postorder(Node.Left, idx, nd);
        Postorder(Node.Right, idx, nd);

        nd[idx] := Node.getDraft();
        Inc(idx);
    end;
end;

procedure TAVLTree.Levelorder(Node: TNode);
var
    queue: TList;
    curr: TNode;
begin
    if Node = nil then Exit;

    queue := TList.Create;
    try
        queue.Add(Node);

        while queue.Count > 0 do
        begin
            curr := TNode(queue[0]);
            queue.Delete(0);
            Write(curr.Draft.getID(), ' ');

            if curr.Left <> nil then
                queue.Add(curr.Left);
            if curr.Right <> nil then
                queue.Add(curr.Right);
        end;
    finally
        queue.Free;
    end;
end;

procedure TAVLTree.GenDot(username: String);
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    nodeStr: String;
    basePath: String;
    nodeName: String;
    nodeInfo: String;

begin
    basePath := ExtractFilePath(Application.ExeName) + '../' + username + '-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'AVLTree_drafts.dot';
    svgFilePath := basePath + 'AVLTree_drafts.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn('DOT file path: ', filePath);
    WriteLn('SVG file path: ', svgFilePath);
    WriteLn('DOT file opened for writing.');

    Writeln(dotFile, 'graph AVLTree {');
    Writeln(dotFile, '    label="AVL Tree";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=box, fillcolor=lightgreen, style=filled];');
    GenDot(Root, dotFile);
    Writeln(dotFile, '}');

    CloseFile(dotFile);
    WriteLn('DOT file written and closed.');

    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'dot -Tsvg ' + filePath + ' -o ' + svgFilePath;
        // Writeln('Executing command: ', AProcess.CommandLine);
        AProcess.Options := [poWaitOnExit];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;

    // Open the generated SVG
    if FileExists(svgFilePath) then
    begin
        AProcess := TProcess.Create(nil);
        try
            AProcess.CommandLine := 'xdg-open ' + svgFilePath;
            AProcess.Options := [];
            AProcess.Execute;
        finally
            AProcess.Free;
        end;
    end
    else
    begin
        WriteLn('Error: SVG file was not generated: ');
    end;
end;

procedure TAVLTree.GenDot(var Node: TNode; var dotStr: TextFile);
begin
    if Node <> nil then
    begin
        WriteLn(dotStr, Format('    %d [label="%s"];', [Node.Draft.getID(), Node.GetInfo()]));
        if Node.Left <> nil then
            WriteLn(dotStr, Format('    %d -- %d;', [Node.Draft.getID(), Node.Left.Draft.getID()]));
        if Node.Right <> nil then
            WriteLn(dotStr, Format('    %d -- %d;', [Node.Draft.getID(), Node.Right.Draft.getID()]));

        GenDot(Node.Left, dotStr);
        GenDot(Node.Right, dotStr);
    end;
end;

function TAVLTree.Magic(Node: TNode): Integer;
begin
    if Node <> nil then
        Result := Node.Draft.getID() + Magic(Node.Right) - Magic(Node.Left)
    else
        Result := 0;
end;

end.
