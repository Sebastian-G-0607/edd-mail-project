unit Login;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User, rootMenu;

type

  { TloginForm }

  TloginForm = class(TForm)
    createAccountButton: TButton;
    loginButton: TButton;
    passwordTextBox: TEdit;
    EDDMailLabel: TLabel;
    loginLabel: TLabel;
    userTextBox: TEdit;
    usernameLabel: TLabel;
    passwordLabel: TLabel;
    emailLabel: TLabel; // Nuevo label para mostrar el email
    procedure createAccountButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure loginButtonClick(Sender: TObject);
    procedure usernameLabelClick(Sender: TObject);
    procedure userTextBoxChange(Sender: TObject);
  private

  public

  end;

var
  loginForm: TloginForm;

implementation

{$R *.lfm}

{ TloginForm }


procedure TloginForm.loginButtonClick(Sender: TObject);
var
  enteredEmail: string;
  password: string;
begin
  //get the email and password
  enteredEmail := userTextBox.Text;
  password := passwordTextBox.Text;

  if usersList^.includes(enteredEmail) then
  begin
    if enteredEmail = 'root@edd.com' then
    begin
      if password = 'root123' then
      begin
        //clear inputs
        userTextBox.Text := '';
        passwordTextBox.Text := '';
        // create an instance of root form
        if not Assigned(rootForm) then
          rootForm := TrootForm.Create(Self);
        rootForm.Show;
        // Hide the login form
        Self.Hide;
      end;
    end
    else
    begin
      MessageDlg('Hello', 'Hello ' + enteredEmail, mtInformation, [mbOK], 0);
    end;
  end
  else
  begin
    MessageDlg('Login Error', 'Email or password incorrect', mtError, [mbOK], 0);
  end;
end;

procedure TloginForm.usernameLabelClick(Sender: TObject);
begin

end;

procedure TloginForm.userTextBoxChange(Sender: TObject);
begin

end;

procedure TloginForm.createAccountButtonClick(Sender: TObject);
begin

end;

procedure TloginForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
end;

end.

