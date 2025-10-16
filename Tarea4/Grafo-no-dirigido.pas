program GrafoNoDirigido;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils;

type
  // Nodo del grafo
  TNodoGrafo = class
  private
    value: string;
    next: TNodoGrafo;
  public
    constructor Create(avalue: string);
  end;

  // Conexión entre nodos
  edge = record
    rootNode: TNodoGrafo;
    destinationNode: TNodoGrafo;
  end;

  // Clase Graph
  Graph = class
  private
  public
    root: TNodoGrafo;
    connectionCounter: integer;
    connections: array of edge;

    constructor Create;
    procedure CreateNode(value: string);
    procedure CreateConnection(rootNode: string; destinationNode: string);
    function CheckDuplicateConnection(rootNode: TNodoGrafo; destinationNode: TNodoGrafo): boolean;
    function SearchNode(value: string): TNodoGrafo;
    procedure TraverseGraph;
    function GenDot: string;
  end;

// TNodoGrafo constructor
constructor TNodoGrafo.Create(avalue: string);
begin
  value := avalue;
  next := nil;
end;

// constructor
constructor Graph.Create;
begin
  root := nil;
  connectionCounter := 0;
  SetLength(connections, 100);
end;

// create a new node
procedure Graph.CreateNode(value: string);
var
  newNode, current: TNodoGrafo;
begin
  if SearchNode(value) <> nil then
  begin
    Writeln('La ciudad "', value, '" ya existe.');
    Exit;
  end;

  newNode := TNodoGrafo.Create(value);

  if root = nil then
    root := newNode
  else
  begin
    current := root;
    while current.next <> nil do
      current := current.next;
    current.next := newNode;
  end;
end;

procedure Graph.CreateConnection(rootNode: string; destinationNode: string);
var
  nodoInicio, nodoDestino: TNodoGrafo;
  conexion: edge;
begin
  nodoInicio := SearchNode(rootNode);
  nodoDestino := SearchNode(destinationNode);

  if (nodoInicio = nil) or (nodoDestino = nil) then
  begin
    Writeln('Nodo inicio o destinationNode no existe');
    Exit;
  end;

  if CheckDuplicateConnection(nodoInicio, nodoDestino) then
  begin
    Writeln('La conexión entre "', rootNode, '" y "', destinationNode, '" ya existe.');
    Exit;
  end;

  conexion.rootNode := nodoInicio;
  conexion.destinationNode := nodoDestino;
  connections[connectionCounter] := conexion;
  Inc(connectionCounter);
end;

function Graph.CheckDuplicateConnection(rootNode: TNodoGrafo; destinationNode: TNodoGrafo): boolean;
var
  i: integer;
begin
    for i := 0 to connectionCounter - 1 do
    begin
      if (connections[i].rootNode = destinationNode) and (connections[i].destinationNode = rootNode) then
        Exit(True);
    end;
    Result := False;
end;

function Graph.SearchNode(value: string): TNodoGrafo;
var
  current: TNodoGrafo;
begin
  current := root;
  while current <> nil do
  begin
    if current.value = value then
      Exit(current);
    current := current.next;
  end;
  Exit(nil);
end;

procedure Graph.TraverseGraph;
var
  current: TNodoGrafo;
  i: integer;
begin
  Writeln;
  Writeln('--- Nodos ---');
  current := root;
  while current <> nil do
  begin
    Writeln('Ciudad: ', current.value);
    current := current.next;
  end;

  WriteLn();
  Writeln('--- Lista de adyacencia ---');
  for i := 0 to connectionCounter - 1 do
    Writeln('Conexion: ', connections[i].rootNode.value, ' -> ', connections[i].destinationNode.value);
end;

function Graph.GenDot: string;
var
  DOT: TStringList;
  current: TNodoGrafo;
  i: Integer;
begin
  DOT := TStringList.Create;
  try
    DOT.Add('digraph G {');
    DOT.Add('  node [shape=ellipse, style=filled, color=lightgreen];');
    DOT.Add('  edge [arrowhead=none];');

    // Agregar nodos
    current := root;
    while current <> nil do
    begin
      DOT.Add(Format('  %s [label="%s"];', [current.value, current.value]));
      current := current.next;
    end;

    // Agregar connections
    for i := 0 to connectionCounter - 1 do
      DOT.Add(Format('  %s -> %s;', [connections[i].rootNode.value, connections[i].destinationNode.value]));

    DOT.Add('}');
    Result := DOT.Text;
  finally
    DOT.Free;
  end;
end;

// programa principal

var
  Cities: Graph;
  dotCode: string;

begin
  Cities := Graph.Create;
  try
    // Crear nodos
    Cities.CreateNode('A');
    Cities.CreateNode('A');
    Cities.CreateNode('B');
    Cities.CreateNode('C');
    Cities.CreateNode('D');
    Cities.CreateNode('G');

    Cities.CreateConnection('A', 'B');
    Cities.CreateConnection('A', 'G');
    Cities.CreateConnection('B', 'A');
    Cities.CreateConnection('B', 'D');
    Cities.CreateConnection('B', 'C');
    Cities.CreateConnection('G', 'D');

    // Mostrar nodos y connections por consola
    Cities.TraverseGraph;

    // Generar código DOT
    dotCode := Cities.GenDot;
    Writeln;
    Writeln('--- Código Dot ---');
    Writeln(dotCode);

  finally
    Cities.Free;
  end;
end.