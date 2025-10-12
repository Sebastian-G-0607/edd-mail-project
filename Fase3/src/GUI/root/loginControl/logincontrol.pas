  unit LoginControl;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals;

type

  { TLoginControlForm }

  TLoginControlForm = class(TForm)
    reportButton: TButton;
    loginGrid: TStringGrid;
    exportJSONButton: TButton;
    loginLabel: TLabel;
    procedure exportJSONButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure reportButtonClick(Sender: TObject);
    procedure updateGrid();
  private

  public

  end;

var
  LoginControlForm: TLoginControlForm;

implementation

uses
  rootMenu;

{$R *.lfm}

procedure TLoginControlForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TLoginControlForm.exportJSONButtonClick(Sender: TObject);
begin
  loginTrack.ExportJson();
end;

procedure TLoginControlForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(rootForm) then
    rootForm.Show;
end;

procedure TLoginControlForm.reportButtonClick(Sender: TObject);
begin
  loginTrack.GenDot();
  ShowMessage('Reporte generado en la carpeta Root-Reportes');
end;

procedure TLoginControlForm.updateGrid();
var
  i, row: Integer;
begin
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  loginGrid.RowCount := loginTrack.GetLength + 1;

  // fill grid with emails
  for i := loginTrack.GetHeight downto 0 do
  begin
    loginGrid.Cells[0, row] := loginTrack.GetLogins[i].Username;
    loginGrid.Cells[1, row] := DateTimeToStr(loginTrack.GetLogins[i].Login);
    loginGrid.Cells[2, row] := DateTimeToStr(loginTrack.GetLogins[i].Logout);
    Inc(row);
  end;
end;



end.

