unit sendEmailForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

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
    procedure messageMemoChange(Sender: TObject);
    procedure receiverLabelClick(Sender: TObject);
  private

  public

  end;

var
  sendEmailMenu: TsendEmailMenu;

implementation

{$R *.lfm}

{ TsendEmailMenu }

procedure TsendEmailMenu.receiverLabelClick(Sender: TObject);
begin

end;

procedure TsendEmailMenu.messageMemoChange(Sender: TObject);
begin

end;

end.

