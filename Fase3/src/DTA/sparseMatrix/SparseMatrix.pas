unit SparseMatrix;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Process;

type
    TNodeType = (ntInternal, ntHeader);

    // internal nodes
    PInternalNode = ^TInternalNode;
    TInternalNode = record
        nodeType: TNodeType;
        row: string;
        column: string;
        r: Integer;
        c: Integer;
        detail: Integer;
        right: Pointer;
        left: Pointer;
        up: Pointer;
        down: Pointer;
    end;

    // node for header (row/column) and root
    PHeaderNode = ^THeaderNode;
    THeaderNode = record
        nodeType: TNodeType;
        row: string;
        column: string;
        hIndex: Integer;
        next: PHeaderNode;
        previous: PHeaderNode;
        access: PInternalNode; // Points to the first internal node
    end;

    // root node
    PRootNode = ^TRootNode;
    TRootNode = record
        nextRow: PHeaderNode;
        nextColumn: PHeaderNode;
    end;

    PSparseMatrix = ^TSparseMatrix;
    TSparseMatrix = class
        root: PRootNode;
        constructor Create();
        function checkOrCreateRow(row: string): PHeaderNode;
        function checkOrCreateColumn(column: string): PHeaderNode;
        procedure genDot();
        procedure insertToMatrix(row, column: PHeaderNode);
        procedure insert(row, column: string);
    end;

implementation

var
    r: Integer = 0;
    c: Integer = 0;

constructor TSparseMatrix.Create();
begin
    New(root);
    root^.nextRow := nil;
    root^.nextColumn := nil;
end;

function TSparseMatrix.checkOrCreateRow(row: string): PHeaderNode;
var
    previous, current, nextRow: PHeaderNode;
begin
    //if there are already nodes in the list of rows
    if Self.root^.nextRow <> nil then
    begin
        previous := Self.root^.nextRow;
        current := previous^.next;

        if(previous^.row = row) then
        begin
            Result := previous;
            Exit;
        end;

        // we traverse the list of rows until we find the row that matches
        while (current <> nil) and (current^.row <> row) do
        begin
            previous := current;
            current := current^.next;
        end;

        // if we find the row, we return it
        if (current <> nil) and (current^.row = row) then
        begin
            Result := current;
            Exit;
        end
        // if we did not find the row, we create it at the end
        else
        begin
            New(nextRow);
            nextRow^.nodeType := ntHeader;
            nextRow^.row := row;
            nextRow^.column := '';
            nextRow^.next := nil;
            nextRow^.previous := previous;
            previous^.next := nextRow;
            nextRow^.hIndex := r;
            Inc(r);
            Result := nextRow;
            Exit;
        end;
    end
    else
    begin
        // if there are no nodes in the list of rows, we create the first one
        New(nextRow);
        nextRow^.nodeType := ntHeader;
        nextRow^.row := row;
        nextRow^.column := '';
        nextRow^.next := nil;
        nextRow^.previous := nil;
        nextRow^.hIndex := r;
        Inc(r);
        Self.root^.nextRow := nextRow;
        Result := nextRow;
    end;
end;

function TSparseMatrix.checkOrCreateColumn(column: string): PHeaderNode;
var
    previous, current, nextColumn: PHeaderNode;
begin
    if Self.root^.nextColumn <> nil then
    begin
        previous := Self.root^.nextColumn;
        current := previous^.next;

        if(previous^.column = column) then
        begin
            Result := previous;
            Exit;
        end;

        // we traverse the list of rows until we find the row that matches
        while (current <> nil) and (current^.column <> column) do
        begin
            previous := current;
            current := current^.next;
        end;

        // if we find the row, we return it
        if (current <> nil) and (current^.column = column) then
        begin
            Result := current;
            Exit;
        end
        // if we did not find the row, we create it at the end
        else
        begin
            New(nextColumn);
            nextColumn^.nodeType := ntHeader;
            nextColumn^.column := column;
            nextColumn^.row := '';
            nextColumn^.next := nil;
            nextColumn^.previous := previous;
            previous^.next := nextColumn;
            nextColumn^.hIndex := c;
            Inc(c);
            Result := nextColumn;
            Exit;
        end;
    end
    else
    begin
        // if there are no nodes in the list of rows, we create the first one
        New(nextColumn);
        nextColumn^.nodeType := ntHeader;
        nextColumn^.column := column;
        nextColumn^.row := '';
        nextColumn^.next := nil;
        nextColumn^.previous := nil;
        nextColumn^.hIndex := c;
        Inc(c);
        Self.root^.nextColumn := nextColumn;
        Result := nextColumn;
    end;
end;

procedure TSparseMatrix.insert(row, column: String);
var
    rowNode, colNode: PHeaderNode;
begin
    rowNode := checkOrCreateRow(row);
    colNode := checkOrCreateColumn(column);
    insertToMatrix(rowNode, colNode);
end;

procedure TSparseMatrix.insertToMatrix(row, column: PHeaderNode);
var
    newInternal, upNode, temp: PInternalNode;
begin
    //first, check if the row has an access
    if row^.access = nil then
    begin
        New(newInternal);
        //define row and column strings for the internal node
        newInternal^.nodeType := ntInternal;
        newInternal^.row := row^.row;
        newInternal^.column := column^.column;

        newInternal^.detail := 1; // initialize value with 1
        //define indexes of internal node
        newInternal^.r := row^.hIndex;
        newInternal^.c := column^.hIndex;

        //left connection of internal row
        row^.access := newInternal;
        newInternal^.left := row;
        newInternal^.right := nil; //it can not have a right connection because it does not exist any other node in that row

        //check if column has an access (up connection of internal node)
        if column^.access = nil then
        begin
            newInternal^.up := column;
            column^.access := newInternal;
            newInternal^.down := nil;
        end
        else
        begin
            upNode := column^.access;
            while (upNode^.down <> nil) and (PInternalNode(upNode^.down)^.r < newInternal^.r) do
            begin
                upNode := upNode^.down;
            end;
            // check if there are nodes above the new internal node
            if (upNode <> nil) and (upNode^.r < newInternal^.r) then
            begin
                //check if another node exists in the same column below newInternal (adjust down connection)
                if upNode^.down = nil then
                begin
                    upNode^.down := newInternal;
                    newInternal^.up := upNode;                    
                end
                else
                begin
                    temp := upNode^.down;
                    upNode^.down := newInternal;
                    newInternal^.up := upNode;
                    temp^.up := newInternal;
                    newInternal^.down := temp;
                end;
            end
            // the access of the column is below the new node
            else
            begin
                temp := upNode;
                column^.access := newInternal;
                newInternal^.up := column;
                newInternal^.down := temp;
                temp^.up := newInternal;
            end;
        end;
    end
    //access is not null
    else
    begin
        // the access is the node we are looking for
        if column^.hIndex = row^.access^.c then
        begin
            //we already found the new node, update its detail
            row^.access^.detail := row^.access^.detail + 1;
        end
        // the new node is before the access node
        else if column^.hIndex < row^.access^.c then
        begin
            //insert before the access node
            New(newInternal);
            newInternal^.nodeType := ntInternal;
            //define row and column strings for the internal node
            newInternal^.row := row^.row;
            newInternal^.column := column^.column;

            newInternal^.detail := 1; // initialize value with 1
            //define indexes of internal node
            newInternal^.r := row^.hIndex;
            newInternal^.c := column^.hIndex;

            //left connection of internal row
            newInternal^.left := row;
            newInternal^.right := row^.access;
            row^.access^.left := newInternal;
            row^.access := newInternal;

            //check if column has an access (up connection of internal node)
            if column^.access = nil then
            begin
                newInternal^.up := column;
                column^.access := newInternal;
                newInternal^.down := nil;
            end
            else
            begin
                upNode := column^.access;
                while (upNode^.down <> nil) and (PInternalNode(upNode^.down)^.r < newInternal^.r) do
                begin
                    upNode := upNode^.down;
                end;
                // check if there are nodes above the new internal node
                if (upNode <> nil) and (upNode^.r < row^.hIndex) then
                begin
                    //check if another node exists in the same column below newInternal (adjust down connection)
                    if upNode^.down = nil then
                    begin
                        upNode^.down := newInternal;
                        newInternal^.up := upNode;                    
                    end
                    else
                    begin
                        temp := upNode^.down;
                        upNode^.down := newInternal;
                        newInternal^.up := upNode;
                        temp^.up := newInternal;
                        newInternal^.down := temp;
                    end;
                end
                // the access of the column is below the new node
                else
                begin
                    temp := upNode;
                    column^.access := newInternal;
                    newInternal^.up := column;
                    newInternal^.down := temp;
                    temp^.up := newInternal;
                end;
            end;
        end
        // the new node is after the access
        else
        begin
            upNode := row^.access;
            while (upNode^.right <> nil) and (PInternalNode(upNode^.right)^.c <= column^.hIndex) do
            begin
                upNode := upNode^.right;
            end;
            if (upNode <> nil) and (upNode^.right = nil) then //we are inserting at the end of the row
            begin
                if (upNode^.c = column^.hIndex) then
                begin
                    //we already found the new node, update its detail
                    upNode^.detail := upNode^.detail + 1;
                end
                else
                begin
                    New(newInternal);
                    newInternal^.nodeType := ntInternal;
                    //define row and column strings for the internal node
                    newInternal^.row := row^.row;
                    newInternal^.column := column^.column;

                    newInternal^.detail := 1; // initialize value with 1
                    //define indexes of internal node
                    newInternal^.r := row^.hIndex;
                    newInternal^.c := column^.hIndex;

                    //left connection of internal row
                    newInternal^.left := upNode;
                    newInternal^.right := nil;
                    upNode^.right := newInternal;

                    //check if column has an access (up connection of internal node)
                    if column^.access = nil then
                    begin
                        newInternal^.up := column;
                        column^.access := newInternal;
                        newInternal^.down := nil;
                    end
                    else
                    begin
                        upNode := column^.access;
                        while (upNode^.down <> nil) and (PInternalNode(upNode^.down)^.r < newInternal^.r) do
                        begin
                            upNode := upNode^.down;
                        end;
                        // check if there are nodes above the new internal node
                        if (upNode <> nil) and (upNode^.r < newInternal^.r) then
                        begin
                            //check if another node exists in the same column below newInternal (adjust down connection)
                            if upNode^.down = nil then
                            begin
                                upNode^.down := newInternal;
                                newInternal^.up := upNode;                    
                            end
                            else
                            begin
                                temp := upNode^.down;
                                upNode^.down := newInternal;
                                newInternal^.up := upNode;
                                temp^.up := newInternal;
                                newInternal^.down := temp;
                            end;
                        end
                        // the access of the column is below the new node
                        else
                        begin
                            temp := upNode;
                            column^.access := newInternal;
                            newInternal^.up := column;
                            newInternal^.down := temp;
                            temp^.up := newInternal;
                        end;
                    end;    
                end;
            end
            else if (upNode <> nil) and (PInternalNode(upNode)^.right <> nil) then //we are inserting in the middle of the row
            begin
                if (upNode^.c = column^.hIndex) then //the node already exists
                begin
                    //we already found the new node, update its detail
                    upNode^.detail := upNode^.detail + 1;
                end;
            end
            else // we are inserting in the middle of the row a new node
            begin
                New(newInternal);
                newInternal^.nodeType := ntInternal;
                //define row and column strings for the internal node
                newInternal^.row := row^.row;
                newInternal^.column := column^.column;

                newInternal^.detail := 1; // initialize value with 1
                //define indexes of internal node
                newInternal^.r := row^.hIndex;
                newInternal^.c := column^.hIndex;

                //left connection of internal row
                newInternal^.left := upNode;
                newInternal^.right := upNode^.right;
                upNode^.right := newInternal;
                PInternalNode(newInternal^.right)^.left := newInternal;

                //check if column has an access (up connection of internal node)
                if column^.access = nil then
                begin
                    newInternal^.up := column;
                    column^.access := newInternal;
                    newInternal^.down := nil;
                end
                else
                begin
                    upNode := column^.access;
                    while (upNode^.down <> nil) and (PInternalNode(upNode^.down)^.r < newInternal^.r) do
                    begin
                        upNode := upNode^.down;
                    end;
                    // check if there are nodes above the new internal node
                    if (upNode <> nil) and (upNode^.r < newInternal^.r) then
                    begin
                        //check if another node exists in the same column below newInternal (adjust down connection)
                        if upNode^.down = nil then
                        begin
                            upNode^.down := newInternal;
                            newInternal^.up := upNode;                    
                        end
                        else
                        begin
                            temp := upNode^.down;
                            upNode^.down := newInternal;
                            newInternal^.up := upNode;
                            temp^.up := newInternal;
                            newInternal^.down := temp;
                        end;
                    end
                    // the access of the column is below the new node
                    else
                    begin
                        temp := upNode;
                        column^.access := newInternal;
                        newInternal^.up := column;
                        newInternal^.down := temp;
                        temp^.up := newInternal;
                    end;
                end;
            end;
        end;
    end;
end;

procedure TSparseMatrix.genDot();
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    temp: PHeaderNode;
    internalTemp: PInternalNode;
    AProcess: TProcess;
    nodeStr: String;
    basePath: String;
    nodeName: String;
    nodeInfo: String;
    i: Integer;
begin
    if (Self.root^.nextRow = nil) and (Self.root^.nextColumn = nil) then
    begin
        MessageDlg('Info', 'The sparse matrix is empty.', mtInformation, [mbOK], 0);
        Exit;
    end;
    
    basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'sparse_matrix.dot';
    svgFilePath := basePath + 'sparse_matrix.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);
    
    // beginning of dot file
    Writeln(dotFile, 'digraph Sparse {');
    Writeln(dotFile, '    graph [splines=ortho];');
    Writeln(dotFile, '    rankdir=TB;');
    Writeln(dotFile, '    node [shape=record, style=filled, fillcolor=white];');
    Writeln(dotFile, '    label = "Matriz Dispersa (Bitácora)";');

    WriteLn(dotFile, '    nodeRoot [label="Root", shape=plaintext, fillcolor=yellow];');

    //traverse the header column nodes
    temp := Self.root^.nextColumn;
    Write(dotFile, '    { rank=same; nodeRoot;');

    // define column header nodes
    while temp <> nil do
    begin
        Write(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '";');
        temp := temp^.next;
    end;
    Writeln(dotFile, '}');

    //connect root to next column
    Writeln(dotFile, '    nodeRoot' + ' -> "nodeRow' + Self.root^.nextColumn^.row + '_Col' + Self.root^.nextColumn^.column + '" edge[dir="both"];');
    // Writeln(dotFile, '    nodeRow' + Self.root^.nextColumn^.row + '_Col' + Self.root^.nextColumn^.column + ' -> nodeRoot;');

    // define labels of column header nodes
    temp := Self.root^.nextColumn;
    while temp <> nil do
    begin
        Writeln(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '" [label="Receiver: ' + temp^.column + '", shape=plaintext, fillcolor=lightblue];');
        temp := temp^.next;
    end;

    // create links for column header nodes
    temp := Self.root^.nextColumn;
    while temp <> nil do
    begin
        if temp^.next <> nil then
        begin
            // right - left connection, (connect to right with a bidirectional edge)
            Writeln(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '" -> "nodeRow' + temp^.next^.row + '_Col' + temp^.next^.column + '" edge[dir="both"];');
            // Writeln(dotFile, '    nodeRow' + temp^.next^.row + '_Col' + temp^.next^.column + ' -> nodeRow' + temp^.row + '_Col' + temp^.column + ';');
        end;
        temp := temp^.next;
    end;

    //define next row of the root
    Write(dotFile, '    { rank=same;' + ' "nodeRow' + Self.root^.nextRow^.row + '_Col' + Self.root^.nextRow^.column + '";');
    internalTemp := Self.root^.nextRow^.access;

    //make the first row aligned
    while internalTemp <> nil do
    begin
        Write(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '";');
        internalTemp := internalTemp^.right;
    end;
    Writeln(dotFile, '}');

    //row header label
    temp := Self.root^.nextRow;
    Writeln(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '" [label="Sender: ' + temp^.row + '", shape=plaintext, fillcolor=lightgreen];');

    internalTemp := temp^.access;

    //define labels of first row
    while internalTemp <> nil do
    begin
        WriteLn(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" [label="' + IntToStr(internalTemp^.detail) + '"];');
        internalTemp := internalTemp^.right;
    end;

    //define links of first row
    internalTemp := temp^.access;
    // link root to first row
    Writeln(dotFile, '    nodeRoot' + ' -> "nodeRow' + temp^.row + '_Col' + temp^.column + '" edge[dir="both"];');
    // Writeln(dotFile, '    nodeRow' + temp^.row + '_Col' + temp^.column + ' -> nodeRoot;');

    // link header row to its internal node
    Writeln(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '" -> ' + '"nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" edge[dir="both"];');
    // Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> ' + 'nodeRow' + temp^.row + '_Col' + temp^.column + ';');

    while internalTemp <> nil do
    begin
        if internalTemp^.right <> nil then
        begin
            // right - left connection
            Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PInternalNode(internalTemp^.right)^.row + '_Col' + PInternalNode(internalTemp^.right)^.column + '" edge[dir="both"];');
            // Writeln(dotFile, '    nodeRow' + PInternalNode(internalTemp^.right)^.row + '_Col' + PInternalNode(internalTemp^.right)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
            
            //up-down connection
            Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + '" edge[dir="both"];');
            // Writeln(dotFile, '    nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');

            // //down connection
            // Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + PInternalNode(internalTemp^.down)^.row + '_Col' + PInternalNode(internalTemp^.down)^.column + ' edge[dir="both"];');
        end
        else
        begin
            Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + '" edge[dir="both"];');
            // Writeln(dotFile, '    nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' edge[dir="both"];');
        end;
        internalTemp := internalTemp^.right;
    end;

    temp := temp^.next;

    // loop for the remaining rows
    while temp <> nil do
    begin
        internalTemp := temp^.access;

        //make the row aligned
        Write(dotFile, '    { rank=same;' + ' "nodeRow' + temp^.row + '_Col' + temp^.column + '";');
        while internalTemp <> nil do
        begin
            Write(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '";');
            internalTemp := internalTemp^.right;
        end;
        Writeln(dotFile, '}');

        //define row header label
        Writeln(dotFile, '    "nodeRow' + temp^.row + '_Col' + temp^.column + '" [label="Row ' + temp^.row + '", shape=plaintext, fillcolor=lightgreen];');
        internalTemp := temp^.access;

        //define internal labels
        while internalTemp <> nil do
        begin
            WriteLn(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" [label="' + IntToStr(internalTemp^.detail) + '"];');
            internalTemp := internalTemp^.right;
        end;

        internalTemp := temp^.access;
        // link of header row to previous header row
        Writeln(dotFile, '    "nodeRow' + temp^.previous^.row + '_Col' + temp^.previous^.column + '" -> "nodeRow' + temp^.row + '_Col' + temp^.column + '" edge[dir="both"];');
        // Writeln(dotFile, '    nodeRow' + temp^.row + '_Col' + temp^.column + ' -> nodeRow' + temp^.previous^.row + '_Col' + temp^.previous^.column + ';');

        //link of header row to access node
        Writeln(dotFile, '    "nodeRow' + temp^.row   + '_Col' + temp^.column + '" -> "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column +  '" edge[dir="both"];');
        // Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + temp^.row + '_Col' + temp^.column + ';');


        //define connections of internal nodes of the row
        internalTemp := temp^.access;
        while internalTemp <> nil do
        begin
            WriteLn(PHeaderNode(internalTemp^.up)^.nodeType);
            if internalTemp^.up <> nil then
            begin
                if PInternalNode(internalTemp^.up)^.nodeType = ntInternal then
                begin
                    Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PInternalNode(internalTemp^.up)^.row + '_Col' + PInternalNode(internalTemp^.up)^.column + '" edge[dir="both"];');
                    // Writeln(dotFile, '    nodeRow' + PInternalNode(internalTemp^.up)^.row + '_Col' + PInternalNode(internalTemp^.up)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
                end
                else
                begin
                    Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + '" edge[dir="both"];');
                    // Writeln(dotFile, '    nodeRow' + PHeaderNode(internalTemp^.up)^.row + '_Col' + PHeaderNode(internalTemp^.up)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
                end;                
            end;

            // if internalTemp^.down <> nil then
            // begin
            //     Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + PInternalNode(internalTemp^.down)^.row + '_Col' + PInternalNode(internalTemp^.down)^.column + ' edge[dir="both"];');
            //     // Writeln(dotFile, '    nodeRow' + PInternalNode(internalTemp^.down)^.row + '_Col' + PInternalNode(internalTemp^.down)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
            // end;

            if internalTemp^.right <> nil then
            begin
                Writeln(dotFile, '    "nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + '" -> "nodeRow' + PInternalNode(internalTemp^.right)^.row + '_Col' + PInternalNode(internalTemp^.right)^.column + '" edge[dir="both"];');
                // Writeln(dotFile, '    nodeRow' + PInternalNode(internalTemp^.right)^.row + '_Col' + PInternalNode(internalTemp^.right)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
            end;

            // if internalTemp^.left <> nil then
            // begin
            //     if PInternalNode(internalTemp^.left)^.nodeType = ntInternal then
            //     begin
            //         Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + PInternalNode(internalTemp^.left)^.row + '_Col' + PInternalNode(internalTemp^.left)^.column + ';');
            //         // Writeln(dotFile, '    nodeRow' + PInternalNode(internalTemp^.left)^.row + '_Col' + PInternalNode(internalTemp^.left)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
            //     end
            //     else
            //     begin
            //         Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + PHeaderNode(internalTemp^.left)^.row + '_Col' + PHeaderNode(internalTemp^.left)^.column + ';');
            //         // Writeln(dotFile, '    nodeRow' + PHeaderNode(internalTemp^.left)^.row + '_Col' + PHeaderNode(internalTemp^.left)^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ';');
            //     end;  
            // end;

            // Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + internalTemp^.row + '_Col' + IntToStr(internalTemp^.column - 1) + ';');
            // Writeln(dotFile, '    nodeRow' + IntToStr(internalTemp^.row) + '_Col' + IntToStr(internalTemp^.column - 1) + ' -> nodeRow' + IntToStr(internalTemp^.row) + '_Col' + IntToStr(internalTemp^.column) + ';');
            internalTemp := internalTemp^.right;
        end;

        //move to next row
        temp := temp^.next;
    end;

    internalTemp := Self.root^.nextRow^.access;
    while internalTemp^.right <> nil do
    begin
        internalTemp := internalTemp^.right;
    end;
    // Writeln(dotFile, '    nodeRow' + internalTemp^.row + '_Col' + internalTemp^.column + ' -> nodeRow' + PInternalNode(internalTemp^.down)^.row + '_Col' + PInternalNode(internalTemp^.down)^.column + ' edge[dir="both"];');           


    Writeln(dotFile, '}');
    CloseFile(dotFile);

    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'dot -Tsvg ' + filePath + ' -o ' + svgFilePath;
        AProcess.Options := [poWaitOnExit];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;

    // Open the generated SVG
    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'xdg-open ' + svgFilePath;
        AProcess.Options := [];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;

end;

end.