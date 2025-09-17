unit sendDraftForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TsendDraftsForm }

  TsendDraftsForm = class(TForm)
    messageLabel: TLabel;
    messageMemo: TMemo;
    receiverLabel: TLabel;
    receiverTextBox: TEdit;
    sendButton: TButton;
    sendDraftLabel: TLabel;
    subjectButton: TLabel;
    subjectTextBox: TEdit;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure sendButtonClick(Sender: TObject);
  private

  public

  end;

var
  sendDraftsForm: TsendDraftsForm;

implementation

uses
  draftform;

{$R *.lfm}

{ TsendDraftsForm }

procedure TsendDraftsForm.sendButtonClick(Sender: TObject);
begin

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

end.

