unit comunidadesMenu;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals;

type

  { TcomunidadesForm }

  TcomunidadesForm = class(TForm)
    reporteButton: TButton;
    crearButton: TButton;
    nombreTextBox: TEdit;
    Label1: TLabel;
    nombreLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure crearButtonClick(Sender: TObject);
    procedure reporteButtonClick(Sender: TObject);
  private

  public

  end;

var
  comunidadesForm: TcomunidadesForm;

implementation

uses
  rootMenu;

{$R *.lfm}

{ TcomunidadesForm }

procedure TcomunidadesForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  // ------- CAMBIAR POR VARIABLE GLOBAL ----------------
end;

procedure TcomunidadesForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(rootForm) then
    rootForm.Show;
end;

procedure TcomunidadesForm.crearButtonClick(Sender: TObject);
var
  nombre: String;
begin
  nombre := nombreTextBox.Text;
  if nombre <> '' then
  begin
    if BSTComunidades.CrearComunidad(nombre) then
    begin
      MessageDlg('Success', 'The community has been created successfully.', mtInformation, [mbOK], 0);
      nombreTextBox.Text := '';
    end
    else
      MessageDlg('Error', 'Error creating community, please check that the name does not exist and is valid.', mtError, [mbOK], 0);
  end
  else
  begin
    MessageDlg('Error', 'The name cannot be empty', mtError, [mbOK], 0);
  end;
end;

procedure TcomunidadesForm.reporteButtonClick(Sender: TObject);
begin
  BSTComunidades.GenDot(currentUser^.getUsername());
end;

end.

