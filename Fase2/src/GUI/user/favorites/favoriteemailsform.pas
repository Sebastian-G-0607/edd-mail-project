unit favoriteemailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TfavoriteEmailsform }

  TfavoriteEmailForm = class(TForm)
    emailsGrid: TStringGrid;
    favoriteLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
  private

  public

  end;

var
  favoriteEmailForm: TfavoriteEmailForm;

implementation

uses
  userMenu;

{$R *.lfm}

{ TfavoriteEmailsform }

procedure TfavoriteEmailForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TfavoriteEmailForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;


end.

