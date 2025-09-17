unit favoritedetailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Grids, StdCtrls;

type

  { TfavoriteDetailForm }

  TfavoriteDetailForm = class(TForm)
    deleteButton: TButton;
    StringGrid1: TStringGrid;
    procedure deleteButtonClick(Sender: TObject);
  private

  public

  end;

var
  favoriteDetailForm: TfavoriteDetailForm;

implementation

{$R *.lfm}

{ TfavoriteDetailForm }

procedure TfavoriteDetailForm.deleteButtonClick(Sender: TObject);
begin

end;

end.

