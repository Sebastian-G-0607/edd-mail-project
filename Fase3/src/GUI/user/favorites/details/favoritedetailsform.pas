unit favoritedetailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Grids, StdCtrls, Globals, Email;

type

  { TfavoriteDetailForm }

  TfavoriteDetailForm = class(TForm)
    deleteButton: TButton;
    StringGrid1: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure deleteButtonClick(Sender: TObject);
    procedure setFavoriteDetails(email: PEmail);

  private
    SelectedFavorite: PEmail;
  public

  end;

var
  favoriteDetailForm: TfavoriteDetailForm;

implementation

uses
  favoriteemailsform;

{$R *.lfm}

{ TfavoriteDetailForm }

procedure TfavoriteDetailForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TfavoriteDetailForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(favoriteEmailForm) then
    favoriteEmailForm.Show;
end;

procedure TfavoriteDetailForm.deleteButtonClick(Sender: TObject);
var
  favoriteID: Integer;
begin
  favoriteID := SelectedFavorite^.getIntegerID();
  currentUser^.removeFromFavorites(favoriteID);

  if Assigned(Owner) and (Owner is TfavoriteEmailForm) then
    TfavoriteEmailForm(Owner).listFavoriteEmails();
  MessageDlg('Email removed from favorites', mtInformation, [mbOK], 0);
  Self.Close;   
end;

procedure TfavoriteDetailForm.setFavoriteDetails(email: PEmail);
begin
  SelectedFavorite := email;
  // Actualizar la interfaz con los detalles del correo electrónico seleccionado
  StringGrid1.Cells[1, 0] := SelectedFavorite^.getSender();
  StringGrid1.Cells[1, 1] := SelectedFavorite^.getSubject();
  StringGrid1.Cells[1, 2] := DateTimeToStr(SelectedFavorite^.getDate());
  StringGrid1.Cells[1, 3] := SelectedFavorite^.getBody();
end;

end.

