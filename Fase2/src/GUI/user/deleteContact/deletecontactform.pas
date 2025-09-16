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
  private

  public

  end;

var
  deleteContactsForm: TdeleteContactsForm;

implementation

{$R *.lfm}

end.

