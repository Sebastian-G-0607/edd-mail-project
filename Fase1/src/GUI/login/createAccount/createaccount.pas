unit CreateAccount;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User;

type

  { TcreateAccountForm }

  TcreateAccountForm = class(TForm)
    createButton: TButton;
    createAccountLabel: TLabel;
    nameTextBox: TEdit;
    nameLabel: TLabel;
    nameLabel1: TLabel;
    nameLabel2: TLabel;
    nameLabel3: TLabel;
    nameLabel4: TLabel;
    usernameTextBox: TEdit;
    passwordTextBox: TEdit;
    emailTextBox: TEdit;
    numberTextBox: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure createButtonClick(Sender: TObject);
  private

  public

  end;

var
  createAccountForm: TcreateAccountForm;

implementation

uses
  Login;

{$R *.lfm}

{ TcreateAccountForm }

procedure TcreateAccountForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TcreateAccountForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
    CloseAction := caHide;
  if Assigned(loginForm) then
    loginForm.Show;
end;

procedure TcreateAccountForm.createButtonClick(Sender: TObject);
var
  name_, username, password, email, phoneNumber: String;
  newUser: PUser;
begin
  name_ := nameTextBox.Text;
  username := usernameTextBox.Text;
  password := passwordTextBox.Text;
  email := emailTextBox.Text;
  phoneNumber := numberTextBox.Text;

  //create new user
  New(newUser);
  newUser^ := TUser.Create(name_, username, email, password, phoneNumber);
  if usersList^.append(newUser) then // <-- Add the new user to the list
    MessageDlg('Success', 'Account created successfully!', mtInformation, [mbOK], 0)
  else
    MessageDlg('Error', 'Failed to create account. The email you entered might be already in use, please try again.', mtError, [mbOK], 0);
end;

end.

