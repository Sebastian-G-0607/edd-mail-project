unit trashForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TtrashMenuForm }

  TtrashMenuForm = class(TForm)
    deleteButton: TButton;
    searchTextBox: TEdit;
    searchButton: TButton;
    trashGrid: TDrawGrid;
    trashLabel: TLabel;
  private

  public

  end;

var
  trashMenuForm: TtrashMenuForm;

implementation

{$R *.lfm}

end.

