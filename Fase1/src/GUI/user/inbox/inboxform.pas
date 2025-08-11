unit inboxForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids;

type

  { TinboxMenuForm }

  TinboxMenuForm = class(TForm)
    emailsGrid: TDrawGrid;
    unreadEmails: TButton;
    orderInboxButton: TButton;
    inboxLabel: TLabel;
  private

  public

  end;

var
  inboxMenuForm: TinboxMenuForm;

implementation

{$R *.lfm}

{ TinboxMenuForm }

end.

