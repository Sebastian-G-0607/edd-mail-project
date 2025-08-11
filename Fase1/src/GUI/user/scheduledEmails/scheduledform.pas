unit scheduledForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TscheduledMenu }

  TscheduledMenu = class(TForm)
    DrawGrid1: TDrawGrid;
    sendButton: TButton;
    captionLabel: TLabel;
  private

  public

  end;

var
  scheduledMenu: TscheduledMenu;

implementation

{$R *.lfm}

end.

