unit sendDraftForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals, Email, User;

type

  { TsendDraftsForm }

  TsendDraftsForm = class(TForm)
    messageLabel: TLabel;
    messageMemo: TMemo;
    receiverLabel: TLabel;
    receiverTextBox: TEdit;
    sendButton: TButton;
    deleteButton: TButton;
    sendDraftLabel: TLabel;
    subjectButton: TLabel;
    subjectTextBox: TEdit;
    procedure deleteButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure sendButtonClick(Sender: TObject);
    procedure setValues(subject, receiver, message: string);
    procedure setIdDraft(id: integer);
  private

  public

  end;

var
  sendDraftsForm: TsendDraftsForm;
  idDraft: integer;

implementation

uses
  draftform, Draft;

{$R *.lfm}

{ TsendDraftsForm }

procedure TsendDraftsForm.sendButtonClick(Sender: TObject);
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
      EmailsBlockchain.AgregarBloque(enteredEmail);
      // relationsMatrix^.insert(currentUser^.getUsername(), enteredUser^.getUsername());
      //clear inputs
      receiverTextBox.Text := '';
      subjectTextBox.Text := '';
      messageMemo.Text := '';
      //remove draft from list
      currentUser^.removeDraft(idDraft);

      if Assigned(draftsForm) then
        draftsForm.preorderList();
      //close form
      Close;
    end;
  end
  else
  begin
    MessageDlg('Invalid email or recipient', mtError, [mbOK], 0);
  end;
end;
procedure TsendDraftsForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TsendDraftsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(draftsForm) then
    draftsForm.Show;
end;

procedure TsendDraftsForm.deleteButtonClick(Sender: TObject);
var
  tempEmail: PEmail;
  tempDraft: TDraft;

begin
  tempDraft := currentUser^.getDraft(idDraft);

  New(tempEmail);
  tempEmail^ := TEmail.Create(tempDraft.getSender(), tempDraft.getRecipient(), tempDraft.getSubject(), tempDraft.getBody());
  currentUser^.addToTrash(tempEmail);

  currentUser^.removeDraft(idDraft);

  MessageDlg('Draft deleted successfully. You can find it in the trash.', mtInformation, [mbOK], 0);
  if Assigned(draftsForm) then
    draftsForm.preorderList();
  //close form
  Close;
end;

procedure TsendDraftsForm.setIdDraft(id: integer);
begin
  idDraft := id;
end;

procedure TsendDraftsForm.setValues(subject, receiver, message: string);
begin
  subjectTextBox.Text := subject;
  receiverTextBox.Text := receiver;
  messageMemo.Text := message;
end;

end.

