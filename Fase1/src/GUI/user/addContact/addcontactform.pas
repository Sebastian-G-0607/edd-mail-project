unit addcontactform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TaddContactsForm }

  TaddContactsForm = class(TForm)
    addContactMenu: TLabel;
    addButton: TButton;
    emailTextBox: TEdit;
    emailLabel: TLabel;
  private

  public

  end;

var
  addContactsForm: TaddContactsForm;

implementation

{$R *.lfm}

end.

