unit favoriteemailsform;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TfavoriteEmailsform }

  TfavoriteEmailsform = class(TForm)
    emailsGrid: TStringGrid;
    favoriteLabel: TLabel;
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  favoriteEmailsform: TfavoriteEmailsform;

implementation

{$R *.lfm}

{ TfavoriteEmailsform }

procedure TfavoriteEmailsform.FormCreate(Sender: TObject);
begin

end;

end.

