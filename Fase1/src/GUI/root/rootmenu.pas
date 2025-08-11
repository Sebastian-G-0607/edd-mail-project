unit rootMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TrootForm }

  TrootForm = class(TForm)
    relationsButton: TButton;
    uploadButton: TButton;
    usersReportButton: TButton;
    rootLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure rootLabelClick(Sender: TObject);
  private

  public

  end;

var
  rootForm: TrootForm;

implementation

{$R *.lfm}

{ TrootForm }

procedure TrootForm.FormCreate(Sender: TObject);
begin

end;

procedure TrootForm.rootLabelClick(Sender: TObject);
begin

end;

end.

