unit communitiesListForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, BST_Comunidades;

type

  { TcommunitiesForm }

  TcommunitiesForm = class(TForm)
    communitiesLabel: TLabel;
    communitiesGrid: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure communitiesGridClick(Sender: TObject);
    procedure updateCommunitiesGrid();
  private

  public

  end;

var
  communitiesForm: TcommunitiesForm;
  communitiesList: TArrayOfBSTNodes;

implementation

uses
  rootMenu, Globals, communityMessagesForm;

{$R *.lfm}

{ TcommunitiesForm }

procedure TcommunitiesForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  communitiesGrid.OnClick := @communitiesGridClick;
end;

procedure TcommunitiesForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(rootForm) then
    rootForm.Show;
end;

procedure TcommunitiesForm.updateCommunitiesGrid();
var
  i: Integer;
  row: Integer;
begin
  communitiesList := BSTComunidades.ToArray();
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  communitiesGrid.RowCount := Length(communitiesList) + 1;

  // fill grid with emails
  for i := 0 to High(communitiesList) do
  begin
    communitiesGrid.Cells[0, row] := communitiesList[i].GetInfo();
    Inc(row);
  end;
end;

procedure TcommunitiesForm.communitiesGridClick(Sender: TObject);
var
  row: Integer;
begin
  row := communitiesGrid.Row;
  if (row > 0) and (row - 1 <= High(communitiesList)) then
  begin
    if not Assigned(communityMessagesMenu) then
      communityMessagesMenu := TcommunityMessagesForm.Create(Self);
    communityMessagesMenu.SetMessages(communitiesList[row - 1]);
    communityMessagesMenu.Show;
    communityMessagesMenu.BringToFront;
  end;
end;

end.

