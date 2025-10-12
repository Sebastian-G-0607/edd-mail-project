unit Login;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User, rootMenu, userMenu;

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

uses
  CreateAccount, LoginArray;

{$R *.lfm}

{ TloginForm }


procedure TloginForm.loginButtonClick(Sender: TObject);
var
  enteredEmail: string;
  password: string;
  emailUser: PUser;
  comparedUser: PUser;
begin
  //get the email and password
  enteredEmail := userTextBox.Text;
  password := passwordTextBox.Text;

  //get the user with de email
  emailUser := usersList^.includes(enteredEmail);
  if emailUser <> nil then
  begin
      comparedUser := usersList^.checkPassword(password);
      if comparedUser = emailUser then
      begin
        currentUser := emailUser; // Set the global currentUser variable
        if (emailUser^.getPassword()) = 'root123' then
        begin
          //clear inputs
          userTextBox.Text := '';
          passwordTextBox.Text := '';

          // create an instance of root form
          if not Assigned(rootForm) then
          begin
            rootForm := TrootForm.Create(Self);
            Writeln('Login successful for user: ', currentUser^.getUsername());
          end;
          rootForm.Show;

          loginTime := Now;

          // Hide the login form
          Self.Hide;
        end
        else
        begin
          //clear inputs
          userTextBox.Text := '';
          passwordTextBox.Text := '';
          // create an instance of user menu form
          if not Assigned(userMenuForm) then
            userMenuForm := TuserMenuForm.Create(Self);
          userMenuForm.UpdateUserNameLabel();
          userMenuForm.Show;

          loginTime := Now;

          Self.Hide;
        end;
      end
      else
      begin
        MessageDlg('Login Error', 'Email or password incorrect', mtError, [mbOK], 0);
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
  if not Assigned(createAccountForm) then
      createAccountForm := TcreateAccountForm.Create(Self);
    createAccountForm.Show;
    Self.Hide;
end;

procedure TloginForm.FormCreate(Sender: TObject);
begin
  // Centrar el formulario en la pantalla
  Self.Position := poScreenCenter;
  // Hacer que el tamaño del formulario no se pueda modificar
  Self.BorderStyle := bsSingle;
end;

end.

