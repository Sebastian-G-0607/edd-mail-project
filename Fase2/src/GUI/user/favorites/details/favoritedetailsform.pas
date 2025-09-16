unit favoritedetailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Grids, StdCtrls;

type

  { TfavoriteDetailsForm }

  TfavoriteDetailsForm = class(TForm)
    deleteButton: TButton;
    StringGrid1: TStringGrid;
    procedure deleteButtonClick(Sender: TObject);
  private

  public

  end;

var
  favoriteDetailsForm: TfavoriteDetailsForm;

implementation

{$R *.lfm}

{ TfavoriteDetailsForm }

procedure TfavoriteDetailsForm.deleteButtonClick(Sender: TObject);
begin

end;

end.

