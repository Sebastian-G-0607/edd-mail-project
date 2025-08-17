unit sendEmailForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User;

type

  { TsendEmailMenu }

  TsendEmailMenu = class(TForm)
    sendButton: TButton;
    messageMemo: TMemo;
    subjectTextBox: TEdit;
    receiverTextBox: TEdit;
    Label1: TLabel;
    messageLabel: TLabel;
    subjectButton: TLabel;
    receiverLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure messageMemoChange(Sender: TObject);
    procedure receiverLabelClick(Sender: TObject);
    procedure sendButtonClick(Sender: TObject);
  private

  public

  end;

var
  sendEmailMenu: TsendEmailMenu;

implementation

uses
  userMenu;

{$R *.lfm}

{ TsendEmailMenu }

procedure TsendEmailMenu.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TsendEmailMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TsendEmailMenu.receiverLabelClick(Sender: TObject);
begin

end;

procedure TsendEmailMenu.sendButtonClick(Sender: TObject);
var 
  email: string;
  subject: string;
  messageText: string;
  enteredUser: PUser;
begin
  // check if usersList contains the email
  enteredUser := usersList^.includes(email);
  if enteredUser <> nil then
  begin
    email := receiverTextBox.Text;
    subject := subjectTextBox.Text;
    messageText := messageMemo.Text;
  end
  else
  begin
    // User not found, show error message
    MessageDlg('User not found', mtError, [mbOK], 0);
  end;
end;

procedure TsendEmailMenu.messageMemoChange(Sender: TObject);
begin

end;

end.

