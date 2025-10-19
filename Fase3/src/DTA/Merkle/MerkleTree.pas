unit MerkleTree;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Math, Email, fpjson, jsonparser, sha1, Process, Controls, StdCtrls, Forms, Graphics, Dialogs;

type
    TMerkleNode = class
    public
        Hash: String;
        Left, Right: TMerkleNode;
        PrivateEmail: PEmail;

        constructor CreateLeaf(APrivate: PEmail); overload;
        constructor CreateInternal(ALeft, ARight: TMerkleNode); overload;
    private
        function CalculateHash(const LeftHash, RightHash: String): String;
    end;

    TMerkle = class
    private
        Leaves: TList;   // lista de nodos hoja
        Root: TMerkleNode;

        procedure BuildTree;
        procedure GenerateDotRecursive(Node: TMerkleNode; var SL: TStringList; var IdCounter: Integer);
    public
        constructor Create;
        destructor Destroy; override;

        procedure Insert(AEmail: PEmail);
        function GenerateDot: String;
        procedure GenDot(username: String);  // Optional: to generate DOT file and SVG
    end;

implementation

function GetHash(email: PEmail): String;
var
    JSON: TJSONObject;
    Data: String;
    Remitente, Asunto, Fecha, Mensaje: String;
    Digest: TSHA1Digest;
    i: Integer;
begin
    // 1. Crear un JSON con los atributos del Favorito
    JSON := TJSONObject.Create;

    Remitente := email^.getSender;
    Asunto := email^.getSubject;
    Fecha := DateTimeToStr(email^.getDate);
    Mensaje := email^.getBody;

    try
        JSON.Add('Remitente', Remitente);
        JSON.Add('Asunto', Asunto);
        JSON.Add('Fecha', Fecha);
        JSON.Add('Mensaje', Mensaje);
        Data := JSON.AsJSON; // Convertir JSON a cadena
    finally
        JSON.Free;
    end;

    // 2. Calcular el hash SHA-1 de la cadena JSON
    Digest := SHA1String(Data);

    // 3. Convertir el hash binario a formato hexadecimal
    Result := '';
    for i := 0 to High(Digest) do
        Result := Result + LowerCase(IntToHex(Digest[i], 2));
end;


{Implementación MerkleNode}
constructor TMerkleNode.CreateLeaf(APrivate: PEmail);
begin
    // Crea un nodo hoja que representa un Favorito
    PrivateEmail := APrivate;       // Guarda el Favorito en el nodo
    Hash := GetHash(PrivateEmail);  // Calcula el hash del Favorito
    Left := nil;
    Right := nil;
end;

constructor TMerkleNode.CreateInternal(ALeft, ARight: TMerkleNode);
begin
    // Crea un nodo interno a partir de dos nodos hijos
    PrivateEmail := nil;              // Nodo interno no tiene Favorito
    Left := ALeft;
    Right := ARight;

    // Calcular hash del nodo interno combinando los hashes de los hijos
    if Assigned(ARight) then
        Hash := CalculateHash(ALeft.Hash, ARight.Hash)
    else
        Hash := CalculateHash(ALeft.Hash, ALeft.Hash); // Si solo hay hijo izquierdo, se duplica
end;

function TMerkleNode.CalculateHash(const LeftHash, RightHash: String): String;
var
    Combined: String;
    Digest: TSHA1Digest;
    i: Integer;
begin
    // 1. Concatenar los hashes de los hijos
    Combined := LeftHash + RightHash;

    // 2. Calcular SHA-1 del hash combinado
    Digest := SHA1String(Combined);

    // 3. Convertir hash binario a hexadecimal
    Result := '';
    for i := 0 to High(Digest) do
        Result := Result + LowerCase(IntToHex(Digest[i], 2));
end;


{Implementación MerkleTree}
constructor TMerkle.Create;
begin
    Leaves := TList.Create; // Lista para almacenar nodos hoja
    Root := nil;            // Inicialmente no hay raíz
end;

destructor TMerkle.Destroy;
begin
    Leaves.Free;            // Liberar memoria de hojas
    inherited Destroy;
end;

procedure TMerkle.Insert(AEmail: PEmail);
var
    Leaf: TMerkleNode;
begin
    // 1. Crear un nodo hoja con ese Favorito
    Leaf := TMerkleNode.CreateLeaf(AEmail);

    // 3. Agregar la hoja a la lista
    Leaves.Add(Leaf);

    // 4. Reconstruir todo el árbol Merkle
    BuildTree;
end;

procedure TMerkle.BuildTree;
var
    CurrentLevel, NextLevel: TList;
    i: Integer;
    Left, Right, Parent: TMerkleNode;
begin
    // Si no hay hojas, el árbol queda vacío
    if Leaves.Count = 0 then
    begin
        Root := nil;
        Exit;
    end;

    CurrentLevel := TList.Create;
    try
        CurrentLevel.Assign(Leaves); // Nivel inicial = hojas

        // Construir niveles superiores hasta la raíz
        while CurrentLevel.Count > 1 do
        begin
            NextLevel := TList.Create;
            for i := 0 to CurrentLevel.Count - 1 do
            begin
                if i mod 2 = 0 then
                begin
                    Left := TMerkleNode(CurrentLevel[i]);
                    if i + 1 < CurrentLevel.Count then
                        Right := TMerkleNode(CurrentLevel[i+1])
                    else
                        Right := nil;
                    Parent := TMerkleNode.CreateInternal(Left, Right); // Nodo padre
                    NextLevel.Add(Parent);
                end;
            end;
            CurrentLevel.Free;
            CurrentLevel := NextLevel;
        end;

        Root := TMerkleNode(CurrentLevel[0]); // Nodo raíz final
    finally
        CurrentLevel.Free;
    end;
end;

procedure TMerkle.GenerateDotRecursive(Node: TMerkleNode; var SL: TStringList; var IdCounter: Integer);
var
    NodeId, LeftId, RightId: Integer;
    LabelText: String;
begin
    if Node = nil then Exit;

    NodeId := IdCounter;
    Inc(IdCounter);

    // Crear etiqueta para el nodo (Favorito o nodo interno)
    if Assigned(Node.PrivateEmail) then
        LabelText := Format('"De: %s\nAsunto: %s\nFecha: %s\nHash: %s..."',
        [Node.PrivateEmail^.getSender, Node.PrivateEmail^.getSubject, DateTimeToStr(Node.PrivateEmail^.getDate), Copy(Node.Hash, 1, 8)])
    else
        LabelText := Format('"Hash: %s..."', [Copy(Node.Hash, 1, 8)]);

    SL.Add(Format('  node%d [label=%s];', [NodeId, LabelText]));

    // Generar recursivamente nodos hijos
    if Assigned(Node.Left) then
    begin
        LeftId := IdCounter;
        GenerateDotRecursive(Node.Left, SL, IdCounter);
        SL.Add(Format('  node%d -> node%d;', [NodeId, LeftId]));
    end;

    if Assigned(Node.Right) then
    begin
        RightId := IdCounter;
        GenerateDotRecursive(Node.Right, SL, IdCounter);
        SL.Add(Format('  node%d -> node%d;', [NodeId, RightId]));
    end;
end;

function TMerkle.GenerateDot: String;
var
    SL: TStringList;
    Counter: Integer;
begin
    SL := TStringList.Create;
    try
        SL.Add('digraph MerkleTree {');
        SL.Add('  node [shape=record, fillcolor=lightgreen, style=filled];');
        SL.Add('  graph [rankdir=TB];');
        SL.Add('  subgraph cluster_0 {');
        SL.Add('    label="Favoritos";');

        // Si el árbol está vacío
        if Root = nil then
        SL.Add('    empty [label="Árbol vacío"];')
        else
        begin
        Counter := 0;
        GenerateDotRecursive(Root, SL, Counter); // Generar nodos recursivamente
        end;

        SL.Add('  }');
        SL.Add('}');
        Result := SL.Text; // Devolver string DOT completo
    finally
        SL.Free;
    end;
end;

procedure TMerkle.GenDot(username: String);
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

    filePath := basePath + 'MerkleTree_privates.dot';
    svgFilePath := basePath + 'MerkleTree_privates.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn('DOT file path: ', filePath);
    WriteLn('SVG file path: ', svgFilePath);
    WriteLn('DOT file opened for writing.');

    Writeln(dotFile, GenerateDot);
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

end.