unit scheduleForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  DateTimePicker, User, Globals, Email;

type

  { TscheduleMenu }

  TscheduleMenu = class(TForm)
    DateTimePicker1: TDateTimePicker;
    scheduleButton: TButton;
    receiverTextBox: TEdit;
    captionLabel: TLabel;
    dateLabel: TLabel;
    messageLabel: TLabel;
    subjectextBox: TEdit;
    messageTextBox: TEdit;
    subjectLabel: TLabel;
    receiverLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure receiverTextBoxChange(Sender: TObject);
    procedure scheduleButtonClick(Sender: TObject);
  private

  public

  end;

var
  scheduleMenu: TscheduleMenu;

implementation

uses
  userMenu;

{$R *.lfm}

{ TscheduleMenu }

procedure TscheduleMenu.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TscheduleMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TscheduleMenu.receiverTextBoxChange(Sender: TObject);
begin

end;

procedure TscheduleMenu.scheduleButtonClick(Sender: TObject);
var
  receiver, subject, messageText, dateStr: string;
  enteredUser: PUser;
  enteredEmail: PEmail;
  selectedDate: TDateTime;
begin
  receiver := receiverTextBox.Text;
  subject := subjectextBox.Text;
  messageText := messageTextBox.Text;
  selectedDate := DateTimePicker1.DateTime;

  //get the recipient pointer
  enteredUser := usersList^.includes(receiver);

  if enteredUser <> nil then
  begin
    //create email object with date
    New(enteredEmail);
    // create email
    enteredEmail^ := TEmail.Create(currentUser^.getEmail(), receiver, subject, messageText, selectedDate);
    // add to outbox
    currentUser^.addToOutbox(enteredEmail);
    // clear inputs
    receiverTextBox.Text := '';
    subjectextBox.Text := '';
    messageTextBox.Text := '';
    DateTimePicker1.DateTime := Now;
  end
  else
  begin
    MessageDlg('Invalid email or recipient', mtError, [mbOK], 0);
  end;

end;

end.

