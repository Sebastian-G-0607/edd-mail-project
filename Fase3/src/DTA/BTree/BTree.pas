unit BTree;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Process, Controls, StdCtrls, Forms, Graphics, Dialogs, Email;

type
    TBTreeNode = class
    private
        FKeys: array of PEmail;             // Array of keys
        FChildren: array of TBTreeNode;     // Array of child pointers
        FLeaf: Boolean;                     // Boolean indicating if node is leaf
        FCount: Integer;                    // Current number of keys
        FOrder: Integer;                    // Order of the B-Tree

        function IndexOfKey(Key: Integer): Integer;
    public
        constructor Create(AOrder: Integer; ALeaf: Boolean);
        destructor Destroy; override;

        function Search(Key: Integer): TBTreeNode;
        procedure SplitChild(i: Integer);
        procedure InsertNonFull(email: PEmail);
        procedure Remove(Key: Integer);
        procedure RemoveFromLeaf(idx: Integer);
        procedure RemoveFromNonLeaf(idx: Integer);
        function GetPredecessor(idx: Integer): PEmail;
        function GetSuccessor(idx: Integer): PEmail;
        procedure Fill(idx: Integer);
        procedure BorrowFromPrev(idx: Integer);
        procedure BorrowFromNext(idx: Integer);
        procedure Merge(idx: Integer);
        property Leaf: Boolean read FLeaf;
        property Count: Integer read FCount;
    end;

    TBTree = class
    private
        FRoot: TBTreeNode;
        FOrder: Integer;
        procedure Traverse(var node: TBTreeNode);
        procedure TraverseToArray(var node: TBTreeNode; var idx: Integer; var emails: TArrayOfEmails);
    public
        constructor Create(AOrder: Integer);
        destructor Destroy; override;
        procedure Insert(email: PEmail);
        procedure Remove(Key: Integer);
        function Search(Key: Integer): Boolean;
        procedure Traverse();
        function TraverseToArray(): TArrayOfEmails;
        procedure GenDot(username: String);
        procedure TraversalDot(var node: TBTreeNode; var dotStr: TextFile);
        property Order: Integer read FOrder;
    end;


implementation

{ TBTree }

// constructor for B-Tree
constructor TBTree.Create(AOrder: Integer);
begin
    if AOrder < 3 then
        raise Exception.Create('Order must be at least 3');
    FOrder := AOrder;
    FRoot := TBTreeNode.Create(FOrder, True);
end;

destructor TBTree.Destroy;
begin
    FRoot.Free;
    inherited;
end;

// function to insert a new key in the B-Tree
procedure TBTree.Insert(email: PEmail);
var
    r: TBTreeNode;
begin
    r := FRoot;
    // If root is full, then tree grows in height
    if r.Count = (FOrder - 1) then
    begin
        FRoot := TBTreeNode.Create(FOrder, False);    // create a non leaf root
        FRoot.FChildren[0] := r;                      // old root becomes first child of new root
        FRoot.SplitChild(0);                          // split the first child (old root) and move a key to the new root
        
        // New root has two children now. Decide which of the two children is going to have new key
        FRoot.InsertNonFull(email);
    end
    
    // if is not full, call insertNonFull for root
    else
        r.InsertNonFull(email);
end;

// function to remove a key from the B-Tree
procedure TBTree.Remove(Key: Integer);
begin
    if FRoot = nil then Exit;
    
    FRoot.Remove(Key);
    
    if (FRoot.Count = 0) and (not FRoot.Leaf) then
    begin
        FRoot := FRoot.FChildren[0];
    end;
end;

// function to search a key in the B-Tree, it returns true if key is present
function TBTree.Search(Key: Integer): Boolean;
begin
    Result := FRoot.Search(Key) <> nil;
end;

// function to traverse the B-Tree
procedure TBTree.Traverse();
begin
    if FRoot <> nil then
        Traverse(FRoot); // pass the root node to start traversal
end;

// traverse the tree of the root given as parameter. It prints the a representation as a syntax tree
procedure TBTree.Traverse(var node: TBTreeNode);
var
    i: Integer;
begin
    if node <> nil then
    begin
        Write('[');
        for i := 0 to node.FCount - 1 do
            Write(node.FKeys[i]^.getIntegerID, '(', node.FKeys[i]^.getSubject(), ')', '(', node.FKeys[i]^.getBody, ')', ',');
        for i := 0 to node.FCount do
            Traverse(node.FChildren[i]);
        Write(']');
    end;
end;

// function to traverse the B-Tree and return an array of the emails inside the B-Tree
function TBTree.TraverseToArray(): TArrayOfEmails;
var
    emails: TArrayOfEmails;
    i: Integer;
begin
    SetLength(emails, 0);
    i := 0;
    if FRoot <> nil then
        TraverseToArray(FRoot, i, emails);
    Result := emails;
end;

// traverse the tree of the given root node and fill the array with the emails in sorted order
procedure TBTree.TraverseToArray(var node: TBTreeNode; var idx: Integer; var emails: TArrayOfEmails);
var
    i: Integer;
begin
    if node <> nil then
    begin
        SetLength(emails, Length(emails) + node.FCount);    // resize array to hold keys

        for i := 0 to node.FCount - 1 do                    // insert keys into array
        begin
            emails[idx] := node.FKeys[i];
            Inc(idx);
        end;

        for i := 0 to node.FCount do
            TraverseToArray(node.FChildren[i], idx, emails);        // recursively traverse children
    end;
end;

{ TBTreeNode }

// create a B-Tree node
constructor TBTreeNode.Create(AOrder: Integer; ALeaf: Boolean);
var
    i: Integer;
begin
    FOrder := AOrder;                  // set the order of the B-Tree
    FLeaf := ALeaf;                    // set if node is leaf
    SetLength(FKeys, FOrder - 1);      // maximum number of keys is order - 1
    SetLength(FChildren, FOrder);      // maximum number of children is order
    FCount := 0;                       // initialize number of keys as 0
    for i := 0 to FOrder - 1 do
        FChildren[i] := nil;           // initialize child pointers to nil
end;

destructor TBTreeNode.Destroy;
var
    i: Integer;
begin
    for i := 0 to Length(FChildren) - 1 do
        FChildren[i] := nil;
    inherited;
end;

// function to find the first key greater than or equal to Key (ID of email)
function TBTreeNode.IndexOfKey(Key: Integer): Integer;
var
    idx: Integer;
begin
    idx := 0;
    while (idx < FCount) and (FKeys[idx]^.getIntegerID < Key) do
        Inc(idx);
    Result := idx;
end;

// search Key (ID of email) in the B-Tree and return the node containing the key
function TBTreeNode.Search(Key: Integer): TBTreeNode;
var
    i: Integer;
begin
    i := 0;
    while (i < FCount) and (Key > FKeys[i]^.getIntegerID) do
        Inc(i);
    if (i < FCount) and (FKeys[i]^.getIntegerID = Key) then
        Exit(Self);
    if FLeaf then
        Exit(nil)
    else
        Result := FChildren[i].Search(Key);
end;

// split the child[i] of the current node
procedure TBTreeNode.SplitChild(i: Integer);
var
    y, z: TBTreeNode;
    j, mid: Integer;
begin
    y := FChildren[i];                          // y is the node to be split
    z := TBTreeNode.Create(FOrder, y.FLeaf);    // create a new node z which is going to store (t-1) keys of y-node (last 2 keys in this 5-order case)

    mid := (FOrder div 2) - 1;                  // find the middle index (1 in this 5-order case) 
    z.FCount := y.FCount - mid - 1;             // new node z will have (t-1) keys

    for j := 0 to z.FCount - 1 do
        z.FKeys[j] := y.FKeys[j + mid + 1];

    if not y.FLeaf then
    begin
        for j := 0 to z.FCount do
        z.FChildren[j] := y.FChildren[j + mid + 1];
    end;

    y.FCount := mid;

    for j := FCount downto i + 1 do
        FChildren[j + 1] := FChildren[j];

    FChildren[i + 1] := z;

    for j := FCount - 1 downto i do
        FKeys[j + 1] := FKeys[j];

    FKeys[i] := y.FKeys[mid];
    Inc(FCount);
end;

procedure TBTreeNode.InsertNonFull(email: PEmail);
var
    i: Integer;
begin
    i := FCount - 1;    // initialize index as index of rightmost element

    // if the current node is a leaf, insert it here (it inserts up to FOrder-1 keys)
    if FLeaf then
    begin
        // starts comparison at the rightmost element
        while (i >= 0) and (FKeys[i]^.getIntegerID > email^.getIntegerID) do
        begin
            FKeys[i + 1] := FKeys[i];       // shift key to the right if greater than Key
            Dec(i);                         // move to the next key on the left
        end;
        
        // adjust position and insert the new key
        FKeys[i + 1] := email;              // place the new key at found location
        Inc(FCount);                        // increment count of keys in this node
    end

    // if this node is not leaf
    else
    begin
        // find the position of the child which is going to have the new key
        while (i >= 0) and (FKeys[i]^.getIntegerID > email^.getIntegerID) do
            Dec(i);
        
        // adjust position to get the child
        Inc(i);
        
        // see if the found child is full
        if FChildren[i].FCount = (FOrder - 1) then
        begin
            SplitChild(i);              // split child[i] if it is full
            if FKeys[i]^.getIntegerID < email^.getIntegerID then
                Inc(i);
        end;
        
        // if the child is not full, recursively call insertNonFull for that child
        FChildren[i].InsertNonFull(email);
    end;
end;

// procedure to remove the key from a node, it gets Key as a parameter (ID of the email)
procedure TBTreeNode.Remove(Key: Integer);
var
    idx: Integer;
begin
    idx := IndexOfKey(Key);
    
    if (idx < FCount) and (FKeys[idx]^.getIntegerID = Key) then
    begin
        if FLeaf then
            RemoveFromLeaf(idx)
        else
            RemoveFromNonLeaf(idx);
    end
    else
    begin
        if FLeaf then Exit;
            if idx > FCount then Exit;
            
            if FChildren[idx].FCount < ((FOrder - 1) div 2) + 1 then
                Fill(idx);
            
            if idx > FCount then
                FChildren[idx - 1].Remove(Key)
        else
            FChildren[idx].Remove(Key);
    end;
end;

// remove the key present in idx-th position in this node which is a leaf
procedure TBTreeNode.RemoveFromLeaf(idx: Integer);
var
    i: Integer;
begin
    for i := idx + 1 to FCount - 1 do
        FKeys[i - 1] := FKeys[i];

    Dec(FCount);
end;

// remove the key present in idx-th position in this node which is a non-leaf node (it gets the index of the key to be removed)
procedure TBTreeNode.RemoveFromNonLeaf(idx: Integer);
var
    k: Integer;
begin
    // key to be removed
    k := FKeys[idx]^.getIntegerID;
    
    if FChildren[idx].FCount >= ((FOrder - 1) div 2) + 1 then
    begin
        FKeys[idx] := GetPredecessor(idx);                      // get the predecessor of the idx-th key of current node
        FChildren[idx].Remove(FKeys[idx]^.getIntegerID);        // recursively delete the predecessor
    end
    
    else if FChildren[idx + 1].FCount >= ((FOrder - 1) div 2) + 1 then
    begin
        FKeys[idx] := GetSuccessor(idx);
        FChildren[idx + 1].Remove(FKeys[idx]^.getIntegerID);
    end
    
    else
    begin
        Merge(idx);
        FChildren[idx].Remove(k);
    end;
end;

// get the predecessor of the idx-th key in the current node, it returns the predecessor email (used in RemoveFromNonLeaf)
function TBTreeNode.GetPredecessor(idx: Integer): PEmail;
var
    cur: TBTreeNode;
begin
    cur := FChildren[idx];
    while not cur.FLeaf do
        cur := cur.FChildren[cur.FCount];
    Result := cur.FKeys[cur.FCount - 1];
end;

// get the successor of the idx-th key in the current node, it returns the successor email (used in RemoveFromNonLeaf)
function TBTreeNode.GetSuccessor(idx: Integer): PEmail;
var
    cur: TBTreeNode;
begin
    cur := FChildren[idx + 1];
    while not cur.FLeaf do
        cur := cur.FChildren[0];
    Result := cur.FKeys[0];
end;

procedure TBTreeNode.Fill(idx: Integer);
var
    minKeys: Integer;
begin
    minKeys := (FOrder - 1) div 2;
    if (idx <> 0) and (FChildren[idx - 1].FCount >= minKeys + 1) then
        BorrowFromPrev(idx)
    else if (idx <> FCount) and (FChildren[idx + 1].FCount >= minKeys + 1) then
        BorrowFromNext(idx)
    else
    begin
        if idx <> FCount then
            Merge(idx)
        else
            Merge(idx - 1);
    end;
end;

procedure TBTreeNode.BorrowFromPrev(idx: Integer);
var
    child, sibling: TBTreeNode;
    i: Integer;
begin
    child := FChildren[idx];
    sibling := FChildren[idx - 1];
    
    for i := child.FCount - 1 downto 0 do
        child.FKeys[i + 1] := child.FKeys[i];
    
    if not child.FLeaf then
    begin
        for i := child.FCount downto 0 do
            child.FChildren[i + 1] := child.FChildren[i];
    end;
    
    child.FKeys[0] := FKeys[idx - 1];
    
    if not sibling.FLeaf then
        child.FChildren[0] := sibling.FChildren[sibling.FCount];
    
    FKeys[idx - 1] := sibling.FKeys[sibling.FCount - 1];
    Inc(child.FCount);
    Dec(sibling.FCount);
end;

procedure TBTreeNode.BorrowFromNext(idx: Integer);
var
    child, sibling: TBTreeNode;
    i: Integer;
begin
    child := FChildren[idx];
    sibling := FChildren[idx + 1];
    child.FKeys[child.FCount] := FKeys[idx];
    
    if not child.FLeaf then
        child.FChildren[child.FCount + 1] := sibling.FChildren[0];
    
    FKeys[idx] := sibling.FKeys[0];
    
    for i := 1 to sibling.FCount - 1 do
        sibling.FKeys[i - 1] := sibling.FKeys[i];
    
    if not sibling.FLeaf then
    begin
        for i := 1 to sibling.FCount do
            sibling.FChildren[i - 1] := sibling.FChildren[i];
    end;
    
    Inc(child.FCount);
    Dec(sibling.FCount);
end;

procedure TBTreeNode.Merge(idx: Integer);
var
    child, sibling: TBTreeNode;
    i: Integer;
begin
    child := FChildren[idx];
    sibling := FChildren[idx + 1];
    child.FKeys[(child.FCount)] := FKeys[idx];
    
    for i := 0 to sibling.FCount - 1 do
        child.FKeys[i + child.FCount + 1] := sibling.FKeys[i];
    
    if not child.FLeaf then
    begin
        for i := 0 to sibling.FCount do
            child.FChildren[i + child.FCount + 1] := sibling.FChildren[i];
    end;
    
    child.FCount := child.FCount + sibling.FCount + 1;
    
    for i := idx + 1 to FCount - 1 do
        FKeys[i - 1] := FKeys[i];
    
    for i := idx + 2 to FCount do
        FChildren[i - 1] := FChildren[i];
    
    Dec(FCount);
    sibling.Free;
end;

procedure TBTree.GenDot(username: String);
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

    filePath := basePath + 'BTree_favorites.dot';
    svgFilePath := basePath + 'BTree_favorites.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn('DOT file path: ', filePath);
    WriteLn('SVG file path: ', svgFilePath);

    Writeln(dotFile, 'graph BTree {');
    Writeln(dotFile, '    label="B Tree";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=Mrecord, fillcolor=lightblue, style=filled];');

    TraversalDot(FRoot, dotFile);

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

procedure TBTree.TraversalDot(var node: TBTreeNode; var dotStr: TextFile);
var
    i: Integer;
    id, childId, lbl, str: string;
begin
    if node = nil then Exit;

    id := 'N' + IntToHex(PtrUInt(node), 8);
    lbl := '|';
    
    for i := 1 to node.Count do
    begin
        lbl := lbl + '{' +  node.FKeys[i - 1]^.toString() + '}|';
    end;

    str := '    ' + id + ' [label="' + lbl + '"];';

    Writeln(dotStr, str);

    for i := 0 to node.FCount do
    begin
        if node.FChildren[i] <> nil then
        begin
            childId := 'N' + IntToHex(PtrUInt(node.FChildren[i]), 8);
            str := '    ' + id + ' -- ' + childId + ';';
            Writeln(dotStr, str);
            TraversalDot(node.FChildren[i], dotStr);
        end;
    end;
end;

end.
