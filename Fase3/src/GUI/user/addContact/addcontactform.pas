unit addcontactform;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User;

type

  { TaddContactsForm }

  TaddContactsForm = class(TForm)
    addContactMenu: TLabel;
    addButton: TButton;
    emailTextBox: TEdit;
    emailLabel: TLabel;
    procedure addButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
  private

  public

  end;

var
  addContactsForm: TaddContactsForm;

implementation

uses
  userMenu;

{$R *.lfm}

{ TaddContactsForm }

procedure TaddContactsForm.addButtonClick(Sender: TObject);
var
  email: string;
  enteredUser: PUser;
begin
  email := emailTextBox.Text;
  // check if usersList contains the email
  enteredUser := usersList^.includes(email);
  
  if enteredUser <> nil then
  begin
    // User found, proceed with adding contact
    currentUser^.addContact(enteredUser);
    ContactsConnections.CreateConnection(currentUser^.getEmail, enteredUser^.getEmail); // add connection to graph
    // Clear the email input field
    emailTextBox.Text := '';
  end
  else
  begin
    // User not found, show error message
    MessageDlg('User not found', mtError, [mbOK], 0);
  end;
end;

procedure TaddContactsForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TaddContactsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;


end.

