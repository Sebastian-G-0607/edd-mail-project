unit UndirectedGraph;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, Controls, StdCtrls, Graphics, Dialogs, Forms, User;

type
  // Nodo del grafo
  TNodoGrafo = class
  private
    value: PUser;
    next: TNodoGrafo;
  public
    constructor Create(avalue: PUser);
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
    procedure CreateNode(value: PUser);
    procedure CreateConnection(rootNode: string; destinationNode: string);
    function CheckDuplicateConnection(rootNode: TNodoGrafo; destinationNode: TNodoGrafo): boolean;
    function SearchNode(value: string): TNodoGrafo;
    procedure TraverseGraph;
    function GenDot: string;
  end;

implementation

// TNodoGrafo constructor
constructor TNodoGrafo.Create(avalue: PUser);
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
procedure Graph.CreateNode(value: PUser);
var
  newNode, current: TNodoGrafo;
begin
  if SearchNode(value^.getEmail) <> nil then
  begin
    Writeln('El usuario "', value^.getEmail, '" ya existe en el grafo');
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
      begin
        Exit(True);
      end;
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
    if current.value^.getEmail = value then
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
    Writeln('Email: ', current.value^.getEmail);
    current := current.next;
  end;

  WriteLn();
  Writeln('--- Lista de adyacencia ---');
  for i := 0 to connectionCounter - 1 do
    Writeln('Conexion: ', connections[i].rootNode.value^.getEmail, ' -> ', connections[i].destinationNode.value^.getEmail);
end;

function Graph.GenDot: string;
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    nodeStr: String;
    basePath: String;
    nodeName: String;
    nodeInfo: String;
    current: TNodoGrafo;
    i: Integer;

begin

  basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
  WriteLn('Base path: ', basePath);

  if not ForceDirectories(basePath) then
  begin
      MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
      Exit;
  end;

  filePath := basePath + 'UndirectedGraph_Connections.dot';
  svgFilePath := basePath + 'UndirectedGraph_Connections.svg';
  AssignFile(dotFile, filePath);
  Rewrite(dotFile);

  WriteLn('DOT file path: ', filePath);
  WriteLn('SVG file path: ', svgFilePath);
  WriteLn('DOT file opened for writing.');

  Writeln(dotFile, 'digraph UndirectedGraph {');
  Writeln(dotFile, '    label="Undirected Graph";');
  Writeln(dotFile, '    node [shape=ellipse, style=filled, color=lightgreen];');
  Writeln(dotFile, '    edge [arrowhead=none];');

  // Agregar conexiones
  for i := 0 to connectionCounter - 1 do
    WriteLn(dotFile, Format('    "%s" -> "%s";', ['ID: ' + IntToStr(connections[i].rootNode.value^.getID) 
                                                    + '\n' + connections[i].rootNode.value^.getEmail,
                                                    'ID: ' + IntToStr(connections[i].destinationNode.value^.getID) + 
                                                    '\n' + connections[i].destinationNode.value^.getEmail]));
  WriteLn(dotFile, '}');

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