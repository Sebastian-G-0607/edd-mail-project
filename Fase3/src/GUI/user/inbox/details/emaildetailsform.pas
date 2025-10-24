unit emailDetailsForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Grids, StdCtrls, Email, Globals, LZW, Process;

type

  { TemailDetails }

  TemailDetails = class(TForm)
    downloadButton: TButton;
    PrivateButton: TButton;
    favoriteButton: TButton;
    deleteButton: TButton;
    StringGrid1: TStringGrid;
    procedure downloadButtonClick(Sender: TObject);
    procedure favoriteButtonClick(Sender: TObject);
    procedure deleteButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure PrivateButtonClick(Sender: TObject);
    procedure setEmailDetails(email: PEmail);
  private
    SelectedEmail: PEmail;
  public
  end;

var
  emailDetails: TemailDetails;

implementation

uses
  inboxForm;

{$R *.lfm}

{ TemailDetails }

procedure TemailDetails.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TemailDetails.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(Owner) and (Owner is TinboxMenuForm) then
    TinboxMenuForm(Owner).updateEmailGrid();
end;

procedure TemailDetails.PrivateButtonClick(Sender: TObject);
begin
  currentUser^.addToMerkle(SelectedEmail);
  currentUser^.addToPrivates(SelectedEmail);
  MessageDlg('Email added to privates', mtInformation, [mbOK], 0);
end;

procedure TemailDetails.deleteButtonClick(Sender: TObject);
begin
  currentUser^.deleteEmail(SelectedEmail);
  if Assigned(Owner) and (Owner is TinboxMenuForm) then
    TinboxMenuForm(Owner).updateEmailGrid();
  MessageDlg('Email Deleted', mtInformation, [mbOK], 0);
  Self.Close;
end;

procedure TemailDetails.favoriteButtonClick(Sender: TObject);
begin
  if not currentUser^.searchInFavorites(SelectedEmail^.getIntegerID()) then
  begin
    currentUser^.addToFavorites(SelectedEmail);
    MessageDlg('Email added to favorites', mtInformation, [mbOK], 0);
    Exit;
  end;
  MessageDlg('Email is already in favorites', mtInformation, [mbOK], 0);
end;

procedure TemailDetails.downloadButtonClick(Sender: TObject);
var
  LZWCompressor: TLZWCompressor;
  basePath, filePath: String;
begin
  basePath := ExtractFilePath(Application.ExeName) + '../' + currentUser^.getUsername() + '-Reportes/'; 
  filePath := basePath + 'email_' + SelectedEmail^.getID + '.bin';

  LZWCompressor := TLZWCompressor.Create;

  try
    LZWCompressor.SaveToFile(SelectedEmail^.getBody(), filePath);
  finally
    LZWCompressor.Free;
    MessageDlg('Email body saved to ' + filePath, mtInformation, [mbOK], 0);
  end;
end;

procedure TemailDetails.setEmailDetails(email: PEmail);
begin
  SelectedEmail := email;
  // Actualizar la interfaz con los detalles del correo electrónico seleccionado
  StringGrid1.Cells[1, 0] := SelectedEmail^.getSender();
  StringGrid1.Cells[1, 1] := SelectedEmail^.getSubject();
  StringGrid1.Cells[1, 2] := DateTimeToStr(SelectedEmail^.getDate());
  StringGrid1.Cells[1, 3] := SelectedEmail^.getBody();
end;

end.

