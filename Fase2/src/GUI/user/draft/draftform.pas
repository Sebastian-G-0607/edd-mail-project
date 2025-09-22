unit draftform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, AVLTree, Globals;

type

  { TdraftsForm }

  TdraftsForm = class(TForm)
    preorderButton: TButton;
    inorderButton: TButton;
    postorderButton: TButton;
    draftsLabel: TLabel;
    emailsGrid: TStringGrid;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure emailsGridClick(Sender: TObject);
    procedure inorderButtonClick(Sender: TObject);
    procedure postorderButtonClick(Sender: TObject);
    procedure preorderButtonClick(Sender: TObject);
  private

  public
    procedure preorderList();
    procedure inorderList();
    procedure postorderList();

  end;

var
  draftsForm: TdraftsForm;
  draftList: TArrayOfDrafts;

implementation

uses
  userMenu, sendDraftForm, Draft;

{$R *.lfm}

{ TdraftsForm }

procedure TdraftsForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
  emailsGrid.OnClick := @emailsGridClick;
end;

procedure TdraftsForm.inorderButtonClick(Sender: TObject);
begin
  inorderList();
end;

procedure TdraftsForm.postorderButtonClick(Sender: TObject);
begin
  postorderList();
end;

procedure TdraftsForm.preorderButtonClick(Sender: TObject);
begin
  preorderList();
end;

procedure TdraftsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TdraftsForm.preorderList();
var
  i, row: Integer;
begin
  draftList := currentUser^.preorderDrafts();
  // Display the drafts in the grid
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(draftList) + 1;

  // fill grid with emails
  for i := 0 to High(draftList) do
  begin
    emailsGrid.Cells[0, row] := draftList[i].getRecipient();
    emailsGrid.Cells[1, row] := draftList[i].getSubject();
    emailsGrid.Cells[2, row] := draftList[i].getBody();
    Inc(row);
  end;
end;

procedure TdraftsForm.inorderList();
var
  i, row: Integer;
begin
  draftList := currentUser^.inorderDrafts();
  // Display the drafts in the grid
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(draftList) + 1;

  // fill grid with emails
  for i := 0 to High(draftList) do
  begin
    emailsGrid.Cells[0, row] := draftList[i].getRecipient();
    emailsGrid.Cells[1, row] := draftList[i].getSubject();
    emailsGrid.Cells[2, row] := draftList[i].getBody();
    Inc(row);
  end;
end;

procedure TdraftsForm.postorderList();
var
  i, row: Integer;
begin
  draftList := currentUser^.postorderDrafts();
  // Display the drafts in the grid
  row := 1;
  // Configurar columnas y filas antes de llenar el grid
  emailsGrid.RowCount := Length(draftList) + 1;

  // fill grid with emails
  for i := 0 to High(draftList) do
  begin
    emailsGrid.Cells[0, row] := draftList[i].getRecipient();
    emailsGrid.Cells[1, row] := draftList[i].getSubject();
    emailsGrid.Cells[2, row] := draftList[i].getBody();
    Inc(row);
  end;
end;

procedure TdraftsForm.emailsGridClick(Sender: TObject);
var
  row: Integer;
  tempDraft: TDraft;
begin
  row := emailsGrid.Row;
  if (row > 0) and (row - 1 <= High(draftList)) then
  begin
    if not Assigned(sendDraftsForm) then
      sendDraftsForm := TsendDraftsForm.Create(Self);
    tempDraft := draftList[row - 1];
    sendDraftsForm.setValues(tempDraft.getSubject(), tempDraft.getRecipient(), tempDraft.getBody());
    sendDraftsForm.setIdDraft(tempDraft.getID());
    sendDraftsForm.Show;
    sendDraftsForm.BringToFront;
  end;
end;

end.

