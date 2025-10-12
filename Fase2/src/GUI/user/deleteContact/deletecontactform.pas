unit deletecontactform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User;

type

  { TdeleteContactsForm }

  TdeleteContactsForm = class(TForm)
    deleteButton: TButton;
    deleteLabel: TLabel;
    emailLabel: TLabel;
    emailTextBox: TEdit;
    procedure deleteButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  deleteContactsForm: TdeleteContactsForm;

implementation

uses
  userMenu;

{$R *.lfm}

{ TdeleteContactsForm }

procedure TdeleteContactsForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TdeleteContactsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  emailTextBox.Text := '';
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TdeleteContactsForm.deleteButtonClick(Sender: TObject);
var
  email: string;
  user: PUser;
begin
  email := emailTextBox.Text;
  user := usersList^.includesUsername(email);

  if currentUser^.isContactByUsername(email) = False then
  begin
    ShowMessage('The user is not in your contacts.');
    Exit;
  end;

  if user <> nil then
  begin
    currentUser^.deleteContact(user);
    ShowMessage('User deleted successfully.');
    emailTextBox.Text := '';
  end
  else
  begin
    ShowMessage('User not found.');
  end;
end;

end.

