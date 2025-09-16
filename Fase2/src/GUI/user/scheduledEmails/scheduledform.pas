unit scheduledForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, Globals, Email;

type

  { TscheduledMenu }

  TscheduledMenu = class(TForm)
    sendButton: TButton;
    captionLabel: TLabel;
    scheduledGrid: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure sendButtonClick(Sender: TObject);
  private

  public
    procedure showScheduledEmails;

  end;

var
  scheduledMenu: TscheduledMenu;
  scheduledList: PEmailArray;

implementation

uses
  userMenu;

{$R *.lfm}

{ TscheduledMenu }

procedure TscheduledMenu.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TscheduledMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TscheduledMenu.showScheduledEmails;
var
  i: Integer;
  maxIdx: Integer;
  row: Integer;
begin
  // sort the outbox before displaying
  currentUser^.sortOutbox();
  scheduledList := currentUser^.getOutbox();

  scheduledGrid.RowCount := Length(scheduledList) + 1;

  maxIdx := Length(scheduledList);
  row := 1;
  // fill grid with emails
  for i := 0 to (maxIdx - 1) do
  begin
    scheduledGrid.Cells[0, row] := scheduledList[i]^.getSubject();
    scheduledGrid.Cells[1, row] := scheduledList[i]^.getRecipient();
    scheduledGrid.Cells[2, row] := FormatDateTime('dd/mm/yyyy hh:nn:ss', scheduledList[i]^.getDate());
    Inc(row);
  end;


end;

procedure TscheduledMenu.sendButtonClick(Sender: TObject);
begin
  currentUser^.sendEmailsFromOutbox();
  MessageDlg('All scheduled emails have been sent', mtInformation, [mbOK], 0);
  showScheduledEmails;
end;

end.

