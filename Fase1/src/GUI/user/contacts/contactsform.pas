unit contactsForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  ExtCtrls;

type

  { TcontactsMenu }

  TcontactsMenu = class(TForm)
    leftButton: TButton;
    contactsLabel: TLabel;
    DrawGrid1: TDrawGrid;
    rightButton: TButton;
    Splitter1: TSplitter;
  private

  public

  end;

var
  contactsMenu: TcontactsMenu;

implementation

{$R *.lfm}

end.

