program EDDMail;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, datetimectrls, Login, comunidadesMenu, deletecontactform,
favoriteemailsform, favoritedetailsform, draftform, sendDraftForm;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TloginForm, loginForm);
  Application.CreateForm(TdeleteContactsForm, deleteContactsForm);
  Application.CreateForm(TfavoriteEmailForm, favoriteEmailForm);
  Application.CreateForm(TfavoriteDetailForm, favoriteDetailForm);
  Application.CreateForm(TdraftsForm, draftsForm);
  Application.CreateForm(TsendDraftsForm, sendDraftsForm);
  Application.Run;
end.

