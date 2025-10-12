unit sendEmailForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals, User, Email, Draft;

type

  { TsendEmailMenu }

  TsendEmailMenu = class(TForm)
    sendButton: TButton;
    messageMemo: TMemo;
    draftButton: TButton;
    subjectTextBox: TEdit;
    receiverTextBox: TEdit;
    Label1: TLabel;
    messageLabel: TLabel;
    subjectButton: TLabel;
    receiverLabel: TLabel;
    procedure draftButtonClick(Sender: TObject);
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

procedure TsendEmailMenu.draftButtonClick(Sender: TObject);
var 
  email: string;
  subject: string;
  messageText: string;
  enteredUser: PUser;
  draft: TDraft;
begin
  //get texts from inputs 
  email := receiverTextBox.Text;
  subject := subjectTextBox.Text;
  messageText := messageMemo.Text;

  //get the recipient pointer
  enteredUser := usersList^.includes(email);

  if enteredUser <> nil then
  begin
    //create draft object
    draft := TDraft.Create(currentUser^.getEmail(), email, subject, messageText);
    
    //send email and show success message if sent correctly
    // if currentUser^.sendEmail(enteredEmail, enteredUser) then
    // begin
    currentUser^.addDraft(draft);
    MessageDlg('Draft saved successfully', mtInformation, [mbOK], 0);

    //clear inputs
    receiverTextBox.Text := '';
    subjectTextBox.Text := '';
    messageMemo.Text := '';

    currentUser^.printEmails();

    // end;
  end
  else
  begin
    MessageDlg('Invalid email or recipient', mtError, [mbOK], 0);
  end;
end;


procedure TsendEmailMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  //clear inputs
  receiverTextBox.Text := '';
  subjectTextBox.Text := '';
  messageMemo.Text := '';

  //close form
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
  enteredEmail: PEmail;
begin
  //get texts from inputs 
  email := receiverTextBox.Text;
  subject := subjectTextBox.Text;
  messageText := messageMemo.Text;

  //get the recipient pointer
  enteredUser := usersList^.includes(email);

  if enteredUser <> nil then
  begin
    //create email object
    New(enteredEmail);
    enteredEmail^ := TEmail.Create(currentUser^.getEmail(), email, subject, messageText);
    //send email and show success message if sent correctly
    if currentUser^.sendEmail(enteredEmail, enteredUser) then
    begin
      MessageDlg('Email sent successfully', mtInformation, [mbOK], 0);
      // relationsMatrix^.insert(currentUser^.getUsername(), enteredUser^.getUsername());
      EmailsBlockchain.AgregarBloque(enteredEmail);
      //clear inputs
      receiverTextBox.Text := '';
      subjectTextBox.Text := '';
      messageMemo.Text := '';
    end;
  end
  else
  begin
    MessageDlg('Invalid email or recipient', mtError, [mbOK], 0);
  end;
end;

procedure TsendEmailMenu.messageMemoChange(Sender: TObject);
begin

end;

end.

