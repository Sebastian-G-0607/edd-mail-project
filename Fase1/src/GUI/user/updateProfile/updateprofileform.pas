unit updateProfileForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TupdateMenu }

  TupdateMenu = class(TForm)
    updateButton: TButton;
    nameTextBox: TEdit;
    nameLabel: TLabel;
    nameTextBox1: TEdit;
    nameTextBox2: TEdit;
    nameTextBox3: TEdit;
    usernameLabel: TLabel;
    emailLabel: TLabel;
    phoneNumberLabel: TLabel;
    updateLabel: TLabel;
    procedure usernameLabelClick(Sender: TObject);
  private

  public

  end;

var
  updateMenu: TupdateMenu;

implementation

{$R *.lfm}

{ TupdateMenu }

procedure TupdateMenu.usernameLabelClick(Sender: TObject);
begin

end;

end.

