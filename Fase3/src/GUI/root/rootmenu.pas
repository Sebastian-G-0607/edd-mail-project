unit rootMenu;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, fpjson, jsonparser, Globals, User, Email; 

type

  { TrootForm }

  TrootForm = class(TForm)
    contactsReportButton: TButton;
    communitiesMessagesButton: TButton;
    loginControlButton: TButton;
    blockchainButton: TButton;
    communitiesButton: TButton;
    uploadButton: TButton;
    uploadEmailsButton: TButton;
    uploadContactsButton: TButton;
    usersReportButton: TButton;
    rootLabel: TLabel;
    procedure contactsReportButtonClick(Sender: TObject);
    procedure communitiesButtonClick(Sender: TObject);
    procedure communitiesMessagesButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure loginControlButtonClick(Sender: TObject);
    procedure blockchainButtonClick(Sender: TObject);
    procedure rootLabelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure uploadButtonClick(Sender: TObject);
    procedure uploadContactsButtonClick(Sender: TObject);
    procedure uploadEmailsButtonClick(Sender: TObject);
    procedure usersReportButtonClick(Sender: TObject);
  private

  public

  end;

var
  rootForm: TrootForm;

implementation

uses Login, comunidadesMenu, communitiesListForm, LoginArray, LoginControl;

{$R *.lfm}

{ TrootForm }

procedure TrootForm.uploadButtonClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
  JSONString: TStringList;
  Data: String;
  JSON: TJSONData;
  UsuariosArray: TJSONArray;
  UsuarioObj: TJSONObject;
  i: Integer;
  //pointer to create user
  newUser: PUser;
  errors: Boolean;
begin
  errors := False;
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'JSON files|*.json';
    if OpenDialog.Execute then
    begin
      // verify extension
      if ExtractFileExt(OpenDialog.FileName) <> '.json' then
      begin
        MessageDlg('Error', 'Please select a .json file.', mtError, [mbOK], 0);
        Exit;
      end;

      // read file
      JSONString := TStringList.Create;
      try
        JSONString.LoadFromFile(OpenDialog.FileName);
        Data := JSONString.Text;
        try
          JSON := GetJSON(Data);
        except
          on E: Exception do
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;
        end;

        // Verify that "usuarios" exists
        if not (JSON.FindPath('usuarios') is TJSONArray) then
        begin
          MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
          errors := true;
          Exit;
        end;

        UsuariosArray := TJSONArray(JSON.FindPath('usuarios'));
        for i := 0 to UsuariosArray.Count - 1 do
        begin
          if not (UsuariosArray.Items[i] is TJSONObject) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;
          UsuarioObj := TJSONObject(UsuariosArray.Items[i]);
          // Verifica que existan todas las propiedades requeridas
          if not (UsuarioObj.Find('id') <> nil) or
              not (UsuarioObj.Find('nombre') <> nil) or
              not (UsuarioObj.Find('usuario') <> nil) or
              not (UsuarioObj.Find('email') <> nil) or
              not (UsuarioObj.Find('telefono') <> nil) or
              not (UsuarioObj.Find('password') <> nil) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Continue;
          end;
          if UsuarioObj.Find('id').Value < 1 then
          begin
            errors := True;
            Continue;
          end;
          //create user
          New(newUser);
          newUser^ := TUser.Create(UsuarioObj.Find('id').Value, UsuarioObj.Find('nombre').Value, UsuarioObj.Find('usuario').Value, UsuarioObj.Find('email').Value, UsuarioObj.Find('password').Value, UsuarioObj.Find('telefono').Value);

          if not usersList^.append(newUser) then // <-- Add the new user to the list
            errors := True;

          ContactsConnections.CreateNode(newUser);    // add user to graph
        end;

      finally
        JSONString.Free;
        JSON.Free;
        if errors then
          MessageDlg('Warning', 'Some users were not added due to errors in their data (e.g., duplicate IDs or emails, invalid IDs). Please check the JSON file and try again.', mtWarning, [mbOK], 0)
        else
          MessageDlg('Success', 'All users were added successfully.', mtInformation, [mbOK], 0);
      end;
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TrootForm.uploadContactsButtonClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
  JSONString: TStringList;
  Data: String;
  JSON: TJSONData;
  UsuariosArray: TJSONArray;
  ContactosArray: TJSONArray;
  UsuarioObj: TJSONObject;
  ContactoObj: TJSONObject;
  CurrentUsername, CurrentContact: String;
  i, j: Integer;
  //pointer to create user
  currentUser: PUser;
  Contact: PUser;
  errors: Boolean;
begin
  errors := False;
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'JSON files|*.json';
    if OpenDialog.Execute then
    begin
      // verify extension
      if ExtractFileExt(OpenDialog.FileName) <> '.json' then
      begin
        MessageDlg('Error', 'Please select a .json file.', mtError, [mbOK], 0);
        Exit;
      end;

      // read file
      JSONString := TStringList.Create;
      try
        JSONString.LoadFromFile(OpenDialog.FileName);
        Data := JSONString.Text;
        try
          JSON := GetJSON(Data);
        except
          on E: Exception do
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;
        end;

        // Verify that "Usuarios" exists
        if not (JSON.FindPath('Usuarios') is TJSONArray) then
        begin
          MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
          errors := true;
          Exit;
        end;

        UsuariosArray := TJSONArray(JSON.FindPath('Usuarios'));
        for i := 0 to UsuariosArray.Count - 1 do
        begin
          if not (UsuariosArray.Items[i] is TJSONObject) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;

          UsuarioObj := TJSONObject(UsuariosArray.Items[i]);
          // Verifica que existan todas las propiedades requeridas
          if not (UsuarioObj.Find('Usuario') <> nil) or
              not (UsuarioObj.Find('Contactos') <> nil) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Continue;
          end;

          CurrentUsername := UsuarioObj.Find('Usuario').Value;
          currentUser := usersList^.includesUsername(CurrentUsername);

          if currentUser = nil then
          begin
            errors := True;
            Continue;
          end;

          // Verify that "Contactos" is an array
          ContactosArray := TJSONArray(UsuarioObj.FindPath('Contactos'));
          if not (ContactosArray is TJSONArray) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Continue;
          end;

          for j := 0 to ContactosArray.Count - 1 do
          begin
            CurrentContact := ContactosArray.Items[j].Value;
            Contact := usersList^.includesUsername(CurrentContact);
            if (Contact = nil) then
            begin
              errors := True;
              Continue;
            end;

            //add contact to user
            if not currentUser^.addContactFromJSON(Contact) then
              errors := True;

            //add connection to graph
            ContactsConnections.CreateConnection(currentUser^.getEmail, Contact^.getEmail);
          end;
        end;

      finally
        JSONString.Free;
        JSON.Free;
        if errors then
          MessageDlg('Warning', 'Some contacts could not be added due to errors in their data (e.g., duplicate IDs or emails, invalid IDs). Please check the JSON file and try again.', mtWarning, [mbOK], 0)
        else
          MessageDlg('Success', 'All users were added successfully.', mtInformation, [mbOK], 0);
      end;
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TrootForm.uploadEmailsButtonClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
  JSONString: TStringList;
  Data: String;
  JSON: TJSONData;
  CorreosArray: TJSONArray;
  UsuarioObj: TJSONObject;
  i: Integer;
  //pointer to create user
  USender: PUser;
  recipient: PUser;
  emailState: Boolean;
  errors: Boolean;
  newEmail: PEmail;
begin
  errors := False;
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'JSON files|*.json';
    if OpenDialog.Execute then
    begin
      // verify extension
      if ExtractFileExt(OpenDialog.FileName) <> '.json' then
      begin
        MessageDlg('Error', 'Please select a .json file.', mtError, [mbOK], 0);
        Exit;
      end;

      // read file
      JSONString := TStringList.Create;
      try
        JSONString.LoadFromFile(OpenDialog.FileName);
        Data := JSONString.Text;
        try
          JSON := GetJSON(Data);
        except
          on E: Exception do
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;
        end;

        // Verify that "correos" exists
        if not (JSON.FindPath('correos') is TJSONArray) then
        begin
          MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
          errors := true;
          Exit;
        end;

        CorreosArray := TJSONArray(JSON.FindPath('correos'));
        for i := 0 to CorreosArray.Count - 1 do
        begin
          if not (CorreosArray.Items[i] is TJSONObject) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Exit;
          end;
          UsuarioObj := TJSONObject(CorreosArray.Items[i]);
          // Verifica que existan todas las propiedades requeridas
          if not (UsuarioObj.Find('id') <> nil) or
              not (UsuarioObj.Find('remitente') <> nil) or
              not (UsuarioObj.Find('destinatario') <> nil) or
              not (UsuarioObj.Find('estado') <> nil) or
              not (UsuarioObj.Find('asunto') <> nil) or
              not (UsuarioObj.Find('mensaje') <> nil) then
          begin
            MessageDlg('Error', 'The file has an error, please check and try again', mtError, [mbOK], 0);
            errors := true;
            Continue;
          end;
          if StrToInt(UsuarioObj.Find('id').Value) <= GetIDCounter() then
          begin
            errors := True;
            Continue;
          end;
          //search users
          USender := usersList^.includes(UsuarioObj.Find('remitente').Value);
          recipient := usersList^.includes(UsuarioObj.Find('destinatario').Value);

          if (USender = nil) or (recipient = nil) then
          begin
            errors := True;
            Continue;
          end;

          //create email
          New(newEmail);

          if UsuarioObj.Find('estado').Value = 'LEÍDO' then
            emailState := True
          else if UsuarioObj.Find('estado').Value = 'NL' then
            emailState := False
          else
          begin
            errors := True;
            Dispose(newEmail);
            Continue;
          end;

          newEmail^ := TEmail.Create(UsuarioObj.Find('remitente').Value, 
                                      UsuarioObj.Find('destinatario').Value,
                                      UsuarioObj.Find('asunto').Value,
                                      UsuarioObj.Find('mensaje').Value,
                                      emailState,
                                      Now);

          // set the new static IDCounter to avoid duplicates
          setIDCounter(StrToInt(UsuarioObj.Find('id').Value));

          //send email
          if not USender^.sendEmailToANonContact(newEmail, recipient) then
          begin
            errors := True;
            Continue;
          end;

          EmailsBlockchain.AgregarBloque(newEmail);

        end;

      finally
        JSONString.Free;
        JSON.Free;
        if errors then
          MessageDlg('Warning', 'Some emails could not be sent due to errors in their data (e.g., IDs already in use, invalid sender or recipient, etc). Please check the JSON file and try again.', mtWarning, [mbOK], 0)
        else
          MessageDlg('Success', 'All emails were sent successfully.', mtInformation, [mbOK], 0);
      end;
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TrootForm.usersReportButtonClick(Sender: TObject);
begin
  usersList^.graph;
end;

procedure TrootForm.FormCreate(Sender: TObject);
begin
  // center the form on the screen
  Self.Position := poScreenCenter;
  //make the form non-resizable
  Self.BorderStyle := bsSingle;
  Self.OnClose := @FormClose; // assign OnClose event handler
end;

procedure TrootForm.loginControlButtonClick(Sender: TObject);
begin
  if not Assigned(LoginControlForm) then
    LoginControlForm := TLoginControlForm.Create(Self);
  LoginControlForm.Show;
  LoginControlForm.updateGrid;
  Self.Hide;
end;

procedure TrootForm.communitiesButtonClick(Sender: TObject);
begin
  if not Assigned(comunidadesForm) then
    comunidadesForm := TcomunidadesForm.Create(Self);
  comunidadesForm.Show;
  Self.Hide;
end;

procedure TrootForm.contactsReportButtonClick(Sender: TObject);
begin
  ContactsConnections.TraverseGraph;
  WriteLn(ContactsConnections.GenDot);
end;

procedure TrootForm.communitiesMessagesButtonClick(Sender: TObject);
begin
  if not Assigned(communitiesForm) then
    communitiesForm := TcommunitiesForm.Create(Self);
  communitiesForm.updateCommunitiesGrid;  
  communitiesForm.Show;
  Self.Hide;
end;

procedure TrootForm.blockchainButtonClick(Sender: TObject);
begin
  EmailsBlockchain.GenerarDOT;
end;

procedure TrootForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  currentLogin: TLoginObject;

begin
  currentLogin := TLoginObject.Create(currentUser^.getUsername());
  currentLogin.SetLogin(loginTime);
  currentLogin.SetLogout(Now);

  loginTrack.AddLogin(currentLogin);
  loginTrack.PrintLogins;

  currentUser := nil;
  
  // Show login form when closing rootForm
  if Assigned(loginForm) then
    loginForm.Show;  
end;

procedure TrootForm.rootLabelClick(Sender: TObject);
begin

end;

end.

