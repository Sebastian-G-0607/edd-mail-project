unit privateEmailsForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Email;

type

  { TprivatesForm }

  TprivatesForm = class(TForm)
    emailsGrid: TStringGrid;
    privatesLabel: TLabel;
    searchButton: TButton;
    searchTextBox: TEdit;
    unreadLabel: TLabel;
    numberLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure searchButtonClick(Sender: TObject);
    procedure showAllEmails;
    procedure emailsGridClick(Sender: TObject);
  private

  public

  end;

var
  privatesForm: TprivatesForm;
  privateEmailsList: TArrayOfEmails;

implementation

uses
  Globals, userMenu, favoritedetailsform;

{$R *.lfm}

{ TprivatesForm }

procedure TprivatesForm.searchButtonClick(Sender: TObject);
var
  i: Integer;
  maxIdx: Integer;
  row: Integer;
  searchText: String;
begin
  // Clean up the grid, keep only the header row (row 0)
  emailsGrid.RowCount := 1;

  searchText := searchTextBox.Text;
  if searchText = '' then
    Self.showAllEmails()
  else
  begin
    maxIdx := Length(privateEmailsList);
    row := 1;
    // fill grid with emails
    for i := 0 to (maxIdx - 1) do
    begin
      if Pos(LowerCase(searchText), LowerCase(privateEmailsList[i]^.getSubject())) = 0 then
        Continue;
      emailsGrid.RowCount := row + 1;
      emailsGrid.Cells[0, row] := privateEmailsList[i]^.getSubject();
      emailsGrid.Cells[1, row] := privateEmailsList[i]^.getSender();
      emailsGrid.Cells[2, row] := privateEmailsList[i]^.getBody();
      Inc(row);
    end;
  end;
end;

procedure TprivatesForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  emailsGrid.OnClick := @emailsGridClick;
end;

procedure TprivatesForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TprivatesForm.showAllEmails;
var
  i: Integer;
  maxIdx: Integer;
  privatesNum: Integer;
  row: Integer;
begin
  privateEmailsList := currentUser^.getPrivates();
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(privateEmailsList) + 1;

  privatesNum := Length(privateEmailsList);
  numberLabel.Caption := IntToStr(privatesNum);

  maxIdx := Length(privateEmailsList);
  row := 1;
  // fill grid with emails
  for i := 0 to (maxIdx - 1) do
  begin
    emailsGrid.Cells[0, row] := privateEmailsList[i]^.getSubject();
    emailsGrid.Cells[1, row] := privateEmailsList[i]^.getSender();
    emailsGrid.Cells[2, row] := privateEmailsList[i]^.getBody();
    Inc(row);
  end;
end;

procedure TprivatesForm.emailsGridClick(Sender: TObject);
var
  row: Integer;
  tempFavorite: PEmail;
begin
  row := emailsGrid.Row;
  if (row > 0) and (row - 1 <= High(privateEmailsList)) then
  begin
    if not Assigned(favoriteDetailForm) then
      favoriteDetailForm := TfavoriteDetailForm.Create(Self);
    favoriteDetailForm.setFavoriteDetails(privateEmailsList[row - 1]);
    favoriteDetailForm.Show;
    favoriteDetailForm.BringToFront;
  end;
end;

end.

