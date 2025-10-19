unit userMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals;

type

  { TuserMenuForm }

  TuserMenuForm = class(TForm)
    addContactButton: TButton;
    favoritesButton: TButton;
    draftsButton: TButton;
    privatesButton: TButton;
    updateButton: TButton;
    reportsButton: TButton;
    contactsButton: TButton;
    programmedButton: TButton;
    programButton: TButton;
    trashButton: TButton;
    sendEmailButton: TButton;
    inboxButton: TButton;
    helloLabel: TLabel;
    postCommunityButton: TButton;
    deleteContactButton: TButton;
    usenameLabel: TLabel;
    procedure deleteContactButtonClick(Sender: TObject);
    procedure favoritesButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure addContactButtonClick(Sender: TObject);
    procedure contactsButtonClick(Sender: TObject);
    procedure inboxButtonClick(Sender: TObject);
    procedure draftsButtonClick(Sender: TObject);
    procedure postCommunityButtonClick(Sender: TObject);
    procedure privatesButtonClick(Sender: TObject);
    procedure programButtonClick(Sender: TObject);
    procedure programmedButtonClick(Sender: TObject);
    procedure reportsButtonClick(Sender: TObject);
    procedure sendEmailButtonClick(Sender: TObject);
    procedure trashButtonClick(Sender: TObject);
    procedure updateButtonClick(Sender: TObject);
    procedure usenameLabelClick(Sender: TObject);
    procedure UpdateUserNameLabel;
  private

  public

  end;

var
  userMenuForm: TuserMenuForm;

implementation

uses
  Login, addcontactform, contactsForm, sendEmailForm, inboxForm, trashForm, scheduleForm, scheduledForm, updateProfileForm, favoriteemailsform, deletecontactform, draftform, postMessageMenu, LoginArray, privateEmailsForm;

{$R *.lfm}

{ TuserMenuForm }

procedure TuserMenuForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose;
end;

procedure TuserMenuForm.favoritesButtonClick(Sender: TObject);
begin
  if not Assigned(favoriteEmailForm) then
    favoriteEmailForm := TfavoriteEmailForm.Create(Self);
  favoriteEmailForm.listFavoriteEmails;
  favoriteEmailForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.deleteContactButtonClick(Sender: TObject);
begin
  if not Assigned(deleteContactsForm) then
    deleteContactsForm := TdeleteContactsForm.Create(Self);
  deleteContactsForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.UpdateUserNameLabel;
begin
  if Assigned(currentUser) then
    usenameLabel.Caption := currentUser^.getUsername()
  else
    usenameLabel.Caption := '';
end;

procedure TuserMenuForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  currentLogin: TLoginObject;
begin
  currentLogin := TLoginObject.Create(currentUser^.getUsername());
  currentLogin.SetLogin(loginTime);
  currentLogin.SetLogout(Now);

  loginTrack.AddLogin(currentLogin);
  loginTrack.PrintLogins;

  currentUser := nil;

  CloseAction := caHide;
  if Assigned(loginForm) then
    loginForm.Show;
end;

procedure TuserMenuForm.usenameLabelClick(Sender: TObject);
begin

end;

procedure TuserMenuForm.inboxButtonClick(Sender: TObject);
begin
  if not Assigned(inboxMenuForm) then
    inboxMenuForm := TinboxMenuForm.Create(Self);
  inboxMenuForm.Show;
  inboxMenuForm.updateEmailGrid;
  Self.Hide;
end;

procedure TuserMenuForm.draftsButtonClick(Sender: TObject);
begin
  if not Assigned(draftsForm) then
    draftsForm := TdraftsForm.Create(Self);
  draftsForm.Show;
  draftsForm.preorderList;
  Self.Hide;
end;

procedure TuserMenuForm.postCommunityButtonClick(Sender: TObject);
begin
  if not Assigned(postMessageForm) then
    postMessageForm := TpostMessageForm.Create(Self);
  postMessageForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.privatesButtonClick(Sender: TObject);
begin
  if not Assigned(privatesForm) then
    privatesForm := TprivatesForm.Create(Self);
  privatesForm.showAllEmails;
  privatesForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.addContactButtonClick(Sender: TObject);
begin
  if not Assigned(addContactsForm) then
    addContactsForm := TaddContactsForm.Create(Self);
  addContactsForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.contactsButtonClick(Sender: TObject);
begin
  if not Assigned(contactsMenu) then
    contactsMenu := TcontactsMenu.Create(Self);
  contactsMenu.Show;
  contactsMenu.LoadContacts;
  Self.Hide;
end;

procedure TuserMenuForm.programButtonClick(Sender: TObject);
begin
  if not Assigned(scheduleMenu) then
    scheduleMenu := TscheduleMenu.Create(Self);
  scheduleMenu.Show;
  Self.Hide;
end;

procedure TuserMenuForm.programmedButtonClick(Sender: TObject);
begin
  if not Assigned(scheduledMenu) then
    scheduledMenu := TscheduledMenu.Create(Self);
  scheduledMenu.Show;
  scheduledMenu.showScheduledEmails;
  Self.Hide;
end;

procedure TuserMenuForm.reportsButtonClick(Sender: TObject);
begin
  currentUser^.generateReports;
end;

procedure TuserMenuForm.sendEmailButtonClick(Sender: TObject);
begin
  if not Assigned(sendEmailMenu) then
    sendEmailMenu := TsendEmailMenu.Create(Self);
  sendEmailMenu.Show;
  Self.Hide;
end;

procedure TuserMenuForm.trashButtonClick(Sender: TObject);
begin
  if not Assigned(trashMenuForm) then
    trashMenuForm := TtrashMenuForm.Create(Self);
  trashMenuForm.showAllTrashItems;
  trashMenuForm.Show;
  Self.Hide;
end;

procedure TuserMenuForm.updateButtonClick(Sender: TObject);
begin
  if not Assigned(updateMenu) then
    updateMenu := TupdateMenu.Create(Self);
  updateMenu.Show;
  updateMenu.getUserData;
  Self.Hide;
end;

end.
