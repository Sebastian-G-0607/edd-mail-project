unit userMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals;

type

  { TuserMenuForm }

  TuserMenuForm = class(TForm)
    addContactButton: TButton;
    contactsButton: TButton;
    programmedButton: TButton;
    programButton: TButton;
    trashButton: TButton;
    sendEmailButton: TButton;
    inboxButton: TButton;
    helloLabel: TLabel;
    usenameLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure addContactButtonClick(Sender: TObject);
    procedure contactsButtonClick(Sender: TObject);
    procedure inboxButtonClick(Sender: TObject);
    procedure programButtonClick(Sender: TObject);
    procedure programmedButtonClick(Sender: TObject);
    procedure sendEmailButtonClick(Sender: TObject);
    procedure trashButtonClick(Sender: TObject);
    procedure usenameLabelClick(Sender: TObject);
    procedure UpdateUserNameLabel;
  private

  public

  end;

var
  userMenuForm: TuserMenuForm;

implementation

uses Login, addcontactform;

{$R *.lfm}

{ TuserMenuForm }

procedure TuserMenuForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TuserMenuForm.UpdateUserNameLabel;
begin
  if Assigned(currentUser) then
    usenameLabel.Caption := currentUser^.getUsername()
  else
    usenameLabel.Caption := '';
end;

procedure TuserMenuForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // Solo desasigna el puntero global, no liberes la memoria aquí
  currentUser := nil;
  CloseAction := caHide;
  if Assigned(loginForm) then
    loginForm.Show;
end;

procedure TuserMenuForm.usenameLabelClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.inboxButtonClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.addContactButtonClick(Sender: TObject);
begin
  if not Assigned(addContactsForm) then
    addContactsForm := TaddContactsForm.Create(Self);
  addContactsForm.Show;
  addContactsForm.BringToFront;
end;

procedure TuserMenuForm.contactsButtonClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.programButtonClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.programmedButtonClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.sendEmailButtonClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.trashButtonClick(Sender: TObject);
begin

end;

end.

end.

