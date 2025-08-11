unit scheduleForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TscheduleMenu }

  TscheduleMenu = class(TForm)
    Button1: TButton;
    receiverTextBox: TEdit;
    Label1: TLabel;
    dateLabel: TLabel;
    messageLabel: TLabel;
    subjectextBox: TEdit;
    messageTextBox: TEdit;
    dateTextBox: TEdit;
    subjectLabel: TLabel;
    receiverLabel: TLabel;
  private

  public

  end;

var
  scheduleMenu: TscheduleMenu;

implementation

{$R *.lfm}

end.

