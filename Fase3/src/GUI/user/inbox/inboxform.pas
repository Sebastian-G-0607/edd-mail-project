unit inboxForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals, Email;

type

  { TinboxMenuForm }

  TinboxMenuForm = class(TForm)
    emailsGrid: TStringGrid;
    unreadLabel: TLabel;
    orderInboxButton: TButton;
    inboxLabel: TLabel;
    unreadNumberLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure unreadNumberLabelClick(Sender: TObject);
    procedure updateEmailGrid();
    procedure orderInboxButtonClick(Sender: TObject);
    procedure unreadEmailsClick(Sender: TObject);
    procedure emailsGridClick(Sender: TObject);
  private

  public
  

  end;

var
  inboxMenuForm: TinboxMenuForm;
  emailList: PEmailArray;

implementation

uses
  userMenu, emailDetailsForm;

{$R *.lfm}

{ TinboxMenuForm }

procedure TinboxMenuForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  emailsGrid.OnClick := @emailsGridClick;
end;

procedure TinboxMenuForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // Cerrar también el formulario de detalles si está abierto
  if Assigned(emailDetails) and emailDetails.Visible then
    emailDetails.Close;
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TinboxMenuForm.unreadNumberLabelClick(Sender: TObject);
begin

end;

procedure TinboxMenuForm.updateEmailGrid();
var
  i, row, unreadEmails: Integer;

begin
  unreadEmails := 0;
  emailList := currentUser^.getEmailList();
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(emailList) + 1;

  // fill grid with emails
  for i := High(emailList) downto 0 do
  begin
    if emailList[i]^.getState() = 'Unread' then
      Inc(unreadEmails);
    emailsGrid.Cells[0, row] := emailList[i]^.getState();
    emailsGrid.Cells[1, row] := emailList[i]^.getSubject();
    emailsGrid.Cells[2, row] := emailList[i]^.getSender();
    Inc(row);
  end;
  // Mostrar la cantidad de correos no leídos
  unreadNumberLabel.Caption := IntToStr(unreadEmails);
end;

procedure TinboxMenuForm.unreadEmailsClick(Sender: TObject);
begin

end;

procedure TinboxMenuForm.orderInboxButtonClick(Sender: TObject);
begin
  currentUser^.sortEmails();
  updateEmailGrid();
end;

procedure TinboxMenuForm.emailsGridClick(Sender: TObject);
var
  row: Integer;
  tempEmail: PEmail;
begin
  row := emailsGrid.Row;
  if (row > 0) and (row - 1 <= High(emailList)) then
  begin
    if not Assigned(emailDetails) then
      emailDetails := TemailDetails.Create(Self);
    tempEmail := emailList[Length(emailList) - row];
    emailDetails.setEmailDetails(tempEmail);
    emailDetails.Show;
    emailDetails.BringToFront;
    tempEmail^.setState(True); // Mark email as read
  end;
end;

end.

