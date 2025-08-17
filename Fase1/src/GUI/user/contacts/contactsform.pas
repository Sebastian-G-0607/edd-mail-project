unit contactsForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids, ExtCtrls, CircularLinkedList, Globals, User;

type

  { TcontactsMenu }

  TcontactsMenu = class(TForm)
    leftButton: TButton;
    contactsLabel: TLabel;
    rightButton: TButton;
    Splitter1: TSplitter;
    contactGrid: TStringGrid;
    procedure contactGridClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure leftButtonClick(Sender: TObject);
    procedure rightButtonClick(Sender: TObject);
  private

  public
    procedure LoadContacts;

  end;

var
  contactsMenu: TcontactsMenu;

implementation

uses
  userMenu;

var
  tempUser: PUser;

{$R *.lfm}

{ TcontactsMenu }

procedure TcontactsMenu.FormCreate(Sender: TObject);
begin
  // center form
  Self.Position := poScreenCenter;
  // make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TcontactsMenu.LoadContacts;
begin
  tempUser := nil;
  if (currentUser <> nil) then
    tempUser := currentUser^.getFirstContact();

  // Llenar la segunda columna si hay contacto
  if tempUser <> nil then
  begin
    contactGrid.Cells[1, 0] := tempUser^.getName();
    contactGrid.Cells[1, 1] := tempUser^.getUsername();
    contactGrid.Cells[1, 2] := tempUser^.getEmail();
    contactGrid.Cells[1, 3] := tempUser^.getNumber();
  end
  else
  begin
    contactGrid.Cells[1, 0] := '';
    contactGrid.Cells[1, 1] := '';
    contactGrid.Cells[1, 2] := '';
    contactGrid.Cells[1, 3] := '';
  end;
end;

procedure TcontactsMenu.contactGridClick(Sender: TObject);
begin

end;

procedure TcontactsMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // Cleanup before closing the contacts menu
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TcontactsMenu.leftButtonClick(Sender: TObject);
begin
  if tempUser <> nil then
  begin
    tempUser := currentUser^.getPreviousContact(tempUser);
    contactGrid.Cells[1, 0] := tempUser^.getName();
    contactGrid.Cells[1, 1] := tempUser^.getUsername();
    contactGrid.Cells[1, 2] := tempUser^.getEmail();
    contactGrid.Cells[1, 3] := tempUser^.getNumber();
  end;
end;

procedure TcontactsMenu.rightButtonClick(Sender: TObject);
begin
  if tempUser <> nil then
  begin
    tempUser := currentUser^.getNextContact(tempUser);
    contactGrid.Cells[1, 0] := tempUser^.getName();
    contactGrid.Cells[1, 1] := tempUser^.getUsername();
    contactGrid.Cells[1, 2] := tempUser^.getEmail();
    contactGrid.Cells[1, 3] := tempUser^.getNumber();
  end;
end;

end.

