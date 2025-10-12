unit updateProfileForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals;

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
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure nameTextBox3Change(Sender: TObject);
    procedure updateButtonClick(Sender: TObject);
    procedure usernameLabelClick(Sender: TObject);
  private

  public
    procedure getUserData();

  end;

var
  updateMenu: TupdateMenu;

implementation

uses
  userMenu;

{$R *.lfm}

{ TupdateMenu }

procedure TupdateMenu.usernameLabelClick(Sender: TObject);
begin

end;

procedure TupdateMenu.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TupdateMenu.getUserData();
begin
  nameTextBox.Text := currentUser^.getName();
  nameTextBox1.Text := currentUser^.getUsername();
  nameTextBox2.Text := currentUser^.getEmail();
  nameTextBox3.Text := currentUser^.getNumber();
end;


procedure TupdateMenu.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  if Assigned(userMenuForm) then
    userMenuForm.Show;
end;

procedure TupdateMenu.nameTextBox3Change(Sender: TObject);
begin

end;

procedure TupdateMenu.updateButtonClick(Sender: TObject);
var
  username, number: String;
begin
  // get username and number from text boxes
  username := nameTextBox1.Text;
  number := nameTextBox3.Text;

  currentUser^.setUsername(username);
  currentUser^.setNumber(number);

  MessageDlg('Profile Updated', 'Your profile has been updated successfully.', mtInformation, [mbOK], 0);
  if Assigned(userMenuForm) then
    userMenuForm.UpdateUserNameLabel;
end;

end.

