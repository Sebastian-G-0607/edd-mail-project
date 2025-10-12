unit communityMessagesForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, BST_Comunidades;

type

  { TcommunityMessagesForm }

  TcommunityMessagesForm = class(TForm)
    messagesGrid: TStringGrid;
    listOfMessagesLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure SetMessages(var node: TBSTNode);
  private

  public

  end;

var
  communityMessagesMenu: TcommunityMessagesForm;
  communityMessages: TArrayOfMensajes;

implementation

uses
  communitiesListForm;

{$R *.lfm}

{ TcommunityMessagesForm }

procedure TcommunityMessagesForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TcommunityMessagesForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(communitiesForm) then
    communitiesForm.Show;
end;

procedure TcommunityMessagesForm.SetMessages(var node: TBSTNode);
var
  i: Integer;
  row: Integer;
begin
  communityMessages := node.GetMensajes();
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  messagesGrid.RowCount := Length(communityMessages) + 1;

  // fill grid with emails
  for i := 0 to High(communityMessages) do
  begin
    messagesGrid.Cells[0, row] := communityMessages[i].GetAutor;
    messagesGrid.Cells[1, row] := communityMessages[i].GetMensaje;
    messagesGrid.Cells[2, row] := DateTimeToStr(communityMessages[i].GetFecha);
    Inc(row);
  end;
end;

end.

