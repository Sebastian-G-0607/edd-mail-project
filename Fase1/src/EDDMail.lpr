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
  Forms, Login, rootMenu, userMenu, inboxForm, sendEmailForm, trashForm,
scheduleForm, scheduledForm, addcontactform, contactsForm, updateProfileForm
  { you can add units after this };

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TloginForm, loginForm);
  Application.CreateForm(TrootForm, rootForm);
  Application.CreateForm(TuserMenuForm, userMenuForm);
  Application.CreateForm(TinboxMenuForm, inboxMenuForm);
  Application.CreateForm(TsendEmailMenu, sendEmailMenu);
  Application.CreateForm(TtrashMenuForm, trashMenuForm);
  Application.CreateForm(TscheduleMenu, scheduleMenu);
  Application.CreateForm(TscheduledMenu, scheduledMenu);
  Application.CreateForm(TaddContactsForm, addContactsForm);
  Application.CreateForm(TcontactsMenu, contactsMenu);
  Application.CreateForm(TupdateMenu, updateMenu);
  Application.Run;
end.

