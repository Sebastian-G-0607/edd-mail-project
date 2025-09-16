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
favoriteemailsform, favoritedetailsform, unit2;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TloginForm, loginForm);
  Application.CreateForm(TdeleteContactsForm, deleteContactsForm);
  Application.CreateForm(TfavoriteEmailsform, favoriteEmailsform);
  Application.CreateForm(TfavoriteDetailsForm, favoriteDetailsForm);
  Application.Run;
end.

