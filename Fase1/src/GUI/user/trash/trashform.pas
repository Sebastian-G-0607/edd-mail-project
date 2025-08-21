unit trashForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals, Email;

type

  { TtrashMenuForm }

  TtrashMenuForm = class(TForm)
    deleteButton: TButton;
    searchTextBox: TEdit;
    searchButton: TButton;
    trashGrid: TStringGrid;
    trashLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure deleteButtonClick(Sender: TObject);
    procedure searchButtonClick(Sender: TObject);
  private

  public
    procedure showAllTrashItems;

  end;

var
  trashMenuForm: TtrashMenuForm;
  trashList: PEmailArray;

implementation

uses
  userMenu;

{$R *.lfm}

{ TtrashMenuForm }

procedure TtrashMenuForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;



procedure TtrashMenuForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TtrashMenuForm.deleteButtonClick(Sender: TObject);
begin

end;

procedure TtrashMenuForm.searchButtonClick(Sender: TObject);
begin

end;

procedure TtrashMenuForm.showAllTrashItems;
var
  i: Integer;
  maxIdx: Integer;
  row: Integer;
begin
  trashList := currentUser^.getTrash();
  // Configurar columnas y filas antes de llenar el grid
  trashGrid.RowCount := Length(trashList) + 1;

  WriteLn('Showing all trash items');
  WriteLn('Number of items in trash: ', Length(trashList));

  maxIdx := Length(trashList);
  row := 1;
  // fill grid with emails
  for i := (maxIdx - 1) downto 0 do
  begin
    trashGrid.Cells[0, row] := trashList[i]^.getState();
    trashGrid.Cells[1, row] := trashList[i]^.getSubject();
    trashGrid.Cells[2, row] := trashList[i]^.getSender();
    Inc(row);
  end;

end;


end.

