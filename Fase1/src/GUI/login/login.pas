unit Login;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User;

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
  Myuser: PUser;

implementation

{$R *.lfm}

{ TloginForm }


procedure TloginForm.loginButtonClick(Sender: TObject);
begin
  Myuser := usersList^.Print();
  Writeln('El email del user es:', Myuser^.Email);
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

