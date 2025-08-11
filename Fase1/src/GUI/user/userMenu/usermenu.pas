unit userMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TuserMenuForm }

  TuserMenuForm = class(TForm)
    addContactButton: TButton;
    contactsButton: TButton;
    programmedButton: TButton;
    programButton: TButton;
    trashButton: TButton;
    sendEmailButton: TButton;
    inboxButton: TButton;
    helloLabel: TLabel;
    usenameLabel: TLabel;
    procedure usenameLabelClick(Sender: TObject);
  private

  public

  end;

var
  userMenuForm: TuserMenuForm;

implementation

{$R *.lfm}

{ TuserMenuForm }

procedure TuserMenuForm.usenameLabelClick(Sender: TObject);
begin

end;

end.

