unit favoriteemailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals, Email;

type

  { TfavoriteEmailsform }

  TfavoriteEmailForm = class(TForm)
    emailsGrid: TStringGrid;
    favoriteLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure emailsGridClick(Sender: TObject);
  private

  public
    procedure listFavoriteEmails();
  end;

var
  favoriteEmailForm: TfavoriteEmailForm;
  favoriteEmails: TArrayOfEmails;

implementation

uses
  userMenu, favoritedetailsform;

{$R *.lfm}

{ TfavoriteEmailsform }

procedure TfavoriteEmailForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  emailsGrid.OnClick := @emailsGridClick;
end;

procedure TfavoriteEmailForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TfavoriteEmailForm.listFavoriteEmails();
var
  i, row: Integer;
begin  
  favoriteEmails := currentUser^.getFavoritesList();

  currentUser^.printFavorites();

  // Display favorites in the grid
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(favoriteEmails) + 1;

  // fill grid with emails
  for i := 0 to High(favoriteEmails) do
  begin
    emailsGrid.Cells[0, row] := favoriteEmails[i]^.getID();
    emailsGrid.Cells[1, row] := favoriteEmails[i]^.getSubject();
    emailsGrid.Cells[2, row] := favoriteEmails[i]^.getSender();
    Inc(row);
  end;
end;

procedure TfavoriteEmailForm.emailsGridClick(Sender: TObject);
var
  row: Integer;
  tempFavorite: PEmail;
begin
  row := emailsGrid.Row;
  if (row > 0) and (row - 1 <= High(favoriteEmails)) then
  begin
    if not Assigned(favoriteDetailForm) then
      favoriteDetailForm := TfavoriteDetailForm.Create(Self);
    favoriteDetailForm.setFavoriteDetails(favoriteEmails[row - 1]);
    favoriteDetailForm.Show;
    favoriteDetailForm.BringToFront;
  end;
end;

end.

