unit postMessageMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TpostMessageForm }

  TpostMessageForm = class(TForm)
    postButton: TButton;
    communityLabel: TLabel;
    messageLabel: TLabel;
    communityTextBox: TEdit;
    messageTextBox: TEdit;
    postMessageLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure postButtonClick(Sender: TObject);
  private

  public

  end;

var
  postMessageForm: TpostMessageForm;

implementation

uses
  Globals, BST_Comunidades, userMenu;

{$R *.lfm}

{ TpostMessageForm }

procedure TpostMessageForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TpostMessageForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  //clear inputs
  communityTextBox.Text := '';
  messageTextBox.Text := '';

  //close form
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TpostMessageForm.postButtonClick(Sender: TObject);
var
  communityName: String;
  messageContent: String;
  newMessage: TMensajeComunidad;
begin
  communityName := communityTextBox.Text;
  messageContent := messageTextBox.Text;
  if (communityName <> '') and (messageContent <> '') then
  begin
    newMessage := TMensajeComunidad.Create(currentUser^.getUsername, messageContent, Now);
    if BSTComunidades.Insert(communityName, newMessage) then
    begin
      MessageDlg('Success', 'Message posted successfully.', mtInformation, [mbOK], 0);
      communityTextBox.Text := '';
      messageTextBox.Text := '';
    end
    else
      MessageDlg('Error', 'Error posting message, please check that the community exists.', mtError, [mbOK], 0);
  end
  else
  begin
    MessageDlg('Error', 'Community name and message content cannot be empty.', mtError, [mbOK], 0);
  end;

end;

end.

