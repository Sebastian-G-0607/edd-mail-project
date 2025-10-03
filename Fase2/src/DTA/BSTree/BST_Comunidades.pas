unit BST_Comunidades;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, Controls, StdCtrls, Forms, Graphics, Dialogs;

type

  TMensajeComunidad = class
  private
    Autor: String;
    Mensaje: String;
    Fecha: TDateTime;
  public
    constructor Create(_Autor: String; _Mensaje: String; _Fecha: TDateTime);
    //getter methods
    property GetAutor: String read Autor;
    property GetMensaje: String read Mensaje;
    property GetFecha: TDateTime read Fecha;
  end;

  TListNode = class
  private
    Mensaje: TMensajeComunidad;
    Next: TListNode;
  public
    constructor Create(_Mensaje: TMensajeComunidad);
  end;

  TArrayOfMensajes = array of TMensajeComunidad;

  TListaMensajes = class
  private
    Head: TListNode;
  public
    constructor Create();
    procedure AddMensaje(Mensaje: TMensajeComunidad);
    function GetMensajes(): TArrayOfMensajes;
    function IsEmpty(): Boolean;
    function GetSize(): Integer;
  end;

  TBSTNode = class
  private
    Nombre: String;
    Mensajes: TListaMensajes;
    FechaCreacion: TDateTime;
    Left, Right: TBSTNode;
  public
    constructor Create();
    function GetInfo(): String;
    function GetMensajes(): TArrayOfMensajes;
    property GetNombre: String read Nombre;
  end;

  TArrayOfBSTNodes = array of TBSTNode;

  TBSTree = class
    Root: TBSTNode;
  public
    constructor Create();
    function CrearComunidad(NombreComunidad: String): Boolean;
    function Search(NombreComunidad: String): TBSTNode;
    function Insert(NombreComunidad: String; Mensaje: TMensajeComunidad): Boolean;
    function ToArray(): TArrayOfBSTNodes;
    procedure ToArray(var node: TBSTNode; var arr: TArrayOfBSTNodes; var index: Integer);
    procedure PrintPreOrder();
    procedure PrintPreOrder(node: TBSTNode);
    procedure GenDot(username: String); overload;
    procedure GenDot(var Node: TBSTNode; var dotStr: TextFile); overload;
  end;

implementation

constructor TMensajeComunidad.Create(_Autor: String; _Mensaje: String; _Fecha: TDateTime);
begin
  Self.Autor := _Autor;
  Self.Mensaje := _Mensaje;
  Self.Fecha := _Fecha;
end;

constructor TListNode.Create(_Mensaje: TMensajeComunidad);
begin
  Self.Mensaje := _Mensaje;
  Self.Next := nil;
end;

constructor TListaMensajes.Create();
begin
  Self.Head := nil;
end;

procedure TListaMensajes.AddMensaje(Mensaje: TMensajeComunidad);
var
  NewNode, Temp: TListNode;
begin
  NewNode := TListNode.Create(Mensaje);
  if Self.Head = nil then
    Self.Head := NewNode
  else
  begin
    Temp := Self.Head;
    while Temp.Next <> nil do
      Temp := Temp.Next;
    Temp.Next := NewNode;
  end;
end;

function TListaMensajes.GetMensajes(): TArrayOfMensajes;
var
  arr: TArrayOfMensajes;
  Temp: TListNode;
begin

  SetLength(arr, 0);
  Temp := Head;

  while Temp <> nil do
  begin
    SetLength(arr, Length(arr) + 1);
    arr[High(arr)] := Temp.Mensaje;
    Temp := Temp.Next;
  end;

  Result := arr;
end;

function TListaMensajes.IsEmpty(): Boolean;
begin
  Result := Head = nil;
end;

function TListaMensajes.GetSize(): Integer;
var
  Temp: TListNode;
  Count: Integer;
begin
  Count := 0;
  Temp := Self.Head;
  while Temp <> nil do
  begin
    Inc(Count);
    Temp := Temp.Next;
  end;
  Result := Count;
end;

constructor TBSTree.Create();
begin
  Self.Root := nil;
end;

function TBSTree.CrearComunidad(NombreComunidad: String): Boolean;
var
  Cur, Parent: TBSTNode;
  Cmp: Integer;
begin
  Result := False;

  if Trim(NombreComunidad) = '' then Exit;

  if Root = nil then
  begin
    Root := TBSTNode.Create;
    Root.Nombre := Trim(NombreComunidad);
    Root.Mensajes := TListaMensajes.Create;
    Root.FechaCreacion := Now;
    Exit(True);
  end;

  if Search(NombreComunidad) <> nil then
  begin
    WriteLn('La comunidad "', NombreComunidad, '" ya existe.');
    Exit(False);
  end;

  Cur := Root;
  Parent := nil;

  while Cur <> nil do
  begin
    Parent := Cur;
    Cmp := AnsiCompareText(Trim(NombreComunidad), Cur.Nombre);
    if Cmp = 0 then Exit(False) // already exists

    else if Cmp < 0 then Cur := Cur.Left
    else Cur := Cur.Right;
  end;

  Cur := TBSTNode.Create;
  Cur.Nombre := Trim(NombreComunidad);
  Cur.Mensajes := TListaMensajes.Create;
  Cur.FechaCreacion := Now;
  if AnsiCompareText(Cur.Nombre, Parent.Nombre) < 0 then
    Parent.Left := Cur
  else
    Parent.Right := Cur;
  
  Result := True;
end;

function TBSTree.Search(NombreComunidad: String): TBSTNode;
var
  Cur: TBSTNode;
  Cmp: Integer;
begin
  Cur := Root;
  while Cur <> nil do
  begin
    Cmp := AnsiCompareText(Trim(NombreComunidad), Cur.Nombre);
    if Cmp = 0 then
      Exit(Cur)
    else if Cmp < 0 then
      Cur := Cur.Left
    else
      Cur := Cur.Right;
  end;
  Result := nil;
end;

function TBSTree.Insert(NombreComunidad: String; Mensaje: TMensajeComunidad): Boolean;
var
  Node: TBSTNode;
begin
  Result := False;

  if Trim(NombreComunidad) = '' then Exit;

  Node := Search(NombreComunidad);

  if Node = nil then Exit;

  if Node.Mensajes = nil then
    Node.Mensajes := TListaMensajes.Create;
  Node.Mensajes.AddMensaje(Mensaje);

  Result := True;
end;

function TBSTree.ToArray(): TArrayOfBSTNodes;
var
  comunidades: TArrayOfBSTNodes;
  index: Integer;
begin
  SetLength(comunidades, 0);
  index := 0;
  ToArray(Root, comunidades, index);
  Result := comunidades;
end;

procedure TBSTree.ToArray(var node: TBSTNode; var arr: TArrayOfBSTNodes; var index: Integer);
begin
  if node = nil then Exit;
  SetLength(arr, index + 1);
  arr[index] := node;
  Inc(index);
  ToArray(node.Left, arr, index);
  ToArray(node.Right, arr, index);
end;

procedure TBSTree.PrintPreOrder();
begin
  PrintPreOrder(Root);
end;

procedure TBSTree.PrintPreOrder(node: TBSTNode);
begin
  if node = nil then Exit;
  WriteLn('Comunidad: ', node.Nombre);
  PrintPreOrder(node.Left);
  PrintPreOrder(node.Right);
end;

procedure TBSTree.GenDot(username: String);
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

    filePath := basePath + 'BSTree_communities.dot';
    svgFilePath := basePath + 'BSTree_communities.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn('DOT file path: ', filePath);
    WriteLn('SVG file path: ', svgFilePath);
    WriteLn('DOT file opened for writing.');

    Writeln(dotFile, 'graph BSTree {');
    Writeln(dotFile, '    label="BSTree";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=box, fillcolor=lightyellow, style=filled];');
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

procedure TBSTree.GenDot(var Node: TBSTNode; var dotStr: TextFile);
begin
    if Node <> nil then
    begin
        WriteLn(dotStr, Format('    %s [label="%s"];', [Node.GetNombre, Node.GetInfo()]));
        if Node.Left <> nil then
            WriteLn(dotStr, Format('    %s -- %s;', [Node.GetNombre, Node.Left.GetNombre]));
        if Node.Right <> nil then
            WriteLn(dotStr, Format('    %s -- %s;', [Node.GetNombre, Node.Right.GetNombre]));

        GenDot(Node.Left, dotStr);
        GenDot(Node.Right, dotStr);
    end;
end;

constructor TBSTNode.Create();
begin
  Nombre := '';
  Mensajes := nil;
  FechaCreacion := 0;
  Left := nil;
  Right := nil;
end;

function TBSTNode.GetInfo(): String;
begin
  Result := 'Comunidad: ' + Nombre + '\n' +
            'Fecha de creación: ' + DateTimeToStr(FechaCreacion) + '\n' +
            'Mensajes publicados: ' + IntToStr(Mensajes.GetSize) + '\n';
end;

function TBSTNode.GetMensajes(): TArrayOfMensajes;
begin
  if Mensajes <> nil then
    Result := Mensajes.GetMensajes()
  else
    SetLength(Result, 0);
end;

end.