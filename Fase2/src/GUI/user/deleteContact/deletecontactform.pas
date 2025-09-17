unit deletecontactform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TdeleteContactsForm }

  TdeleteContactsForm = class(TForm)
    addButton: TButton;
    deleteLabel: TLabel;
    emailLabel: TLabel;
    emailTextBox: TEdit;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  deleteContactsForm: TdeleteContactsForm;

implementation

uses
  userMenu;

{$R *.lfm}

{ TdeleteContactsForm }

procedure TdeleteContactsForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TdeleteContactsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

end.

