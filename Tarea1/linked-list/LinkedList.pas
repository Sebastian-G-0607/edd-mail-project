Program LinkedList;

{$mode objfpc}{$H+}

uses
    Classes, SysUtils, Process, fpjson, jsonparser;

type
    PUser = ^TUser;
    TUser = class
	private
		ID: Integer;
		Name: String;
		Email: String;
		Username: String;
		Password: String;
		Number: String;
    public
        constructor Create(id_: Integer; name_, email_, username_, password_, number_: String);
        function getID(): Integer;
        function getName(): String;
        function getEmail(): String;
        function getUsername(): String;
        function getPassword(): String;
        function getNumber(): String;
        procedure setId(id_: Integer);
    end;
    
    // list node definition
    PNode = ^TNode;
    TNode = record
        user: PUser;
        next: PNode;
    end;

    // simply linked list definition
    PLinkedList = ^TLinkedList;
    TLinkedList = class
    private
        head: PNode;
        tail: PNode;
        count: Integer;
    public
        constructor Create;
        function append(user: PUser): Boolean;
        procedure uploadFile();
        procedure print;
        procedure graph;
    end;

//getters and setters of user
constructor TUser.Create(id_: Integer; name_, email_, username_, password_, number_: String);
begin
    Self.ID := id_;
    Self.Name := name_;
    Self.Email := email_;
    Self.Username := username_;
    Self.Password := password_;
    Self.Number := number_;
end;

function TUser.getID(): Integer;
begin
    Result := Self.ID;
end;

function TUser.getName(): String;
begin
    Result := Self.Name;
end;

function TUser.getEmail(): String;
begin
    Result := Self.Email;
end;

function TUser.getUsername(): String;
begin
    Result := Self.Username;
end;

function TUser.getPassword(): String;
begin
    Result := Self.Password;
end;

function TUser.getNumber(): String;
begin
    Result := Self.Number;
end;

procedure TUser.setId(id_: Integer);
begin
    Self.ID := id_;
end;

procedure TLinkedList.graph;
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    actual: PNode;
    nodeStr: String;
    basePath: String;
begin
    basePath := ExtractFilePath(ParamStr(0)) + 'Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        WriteLn('Error: Could not create directory: ' + basePath);
        Exit;
    end;

    filePath := basePath + 'linked_list.dot';
    svgFilePath := basePath + 'linked_list.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    WriteLn(dotFile, 'digraph LinkedList {');
    WriteLn(dotFile, '  rankdir=LR;');
    WriteLn(dotFile, '  labelloc="t";');
    WriteLn(dotFile, '  label="Linked List";');
    WriteLn(dotFile, '  node [shape=box, style=filled, fillcolor=lightblue];');

    actual := Self.head;
    while actual <> nil do
    begin
        nodeStr := '  node' + IntToStr(actual^.user^.getID()) + ' [label="ID: ' + IntToStr(actual^.user^.getID()) + '\n' +
                'Name: ' + actual^.user^.getName() + '\n' +
                'Username: ' + actual^.user^.getUsername() + '\n' +
                'Email: ' + actual^.user^.getEmail() + '\n' +
                'Phone number: ' + actual^.user^.getNumber() + '"];';
        WriteLn(dotFile, nodeStr);
        actual := actual^.next;
    end;

    actual := Self.head;
    while actual <> nil do
    begin
        if actual^.next <> nil then
        begin
        WriteLn(dotFile, '  node' + IntToStr(actual^.user^.getID()) + ' -> node' + IntToStr(actual^.next^.user^.getID()) + ';');
        end;
        actual := actual^.next;
    end;

    WriteLn(dotFile, '}');
    CloseFile(dotFile);
    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'dot -Tsvg ' + filePath + ' -o ' + svgFilePath;
        AProcess.Options := [poWaitOnExit];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;

    // Open the generated SVG
    AProcess := TProcess.Create(nil);
    try
        AProcess.CommandLine := 'xdg-open ' + svgFilePath;
        AProcess.Options := [];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;
end;

constructor TLinkedList.Create;
begin
    Self.count := 0;
    Self.head := nil;
    Self.tail := nil;
end;

procedure TLinkedList.print;
var
    actual: PNode;
begin
    actual := Self.head;
    WriteLn('Printing info');
    while actual <> nil do
    begin
        // Print user information
        WriteLn('ID: ', actual^.user^.getID());
        WriteLn('Name: ', actual^.user^.getName());
        WriteLn('Email: ', actual^.user^.getEmail());
        WriteLn('Username: ', actual^.user^.getUsername());
        WriteLn('Password: ', actual^.user^.getPassword());
        WriteLn('Number: ', actual^.user^.getNumber());
        WriteLn('-----------------------');
        actual := actual^.next;
    end;
end;


function TLinkedList.append(user: PUser): Boolean;
var
    newNode: PNode;
begin
    Result := False; // Default result
    //initialize node
    New(newNode);
    if Self.count = 0 then
    begin
        //set user ID
        if user^.getID() = -1 then //if user does not have an ID
            user^.setId(Self.count);
        // assign the new user
        newNode^.user := user;
        newNode^.next := nil;
        // insert next element
        Self.head := newNode;
        Self.tail := newNode;
        Self.count := 1; //increment count
    end
    else if Self.count = 1 then
    begin
        //set user ID
        if user^.getID() = -1 then //if user does not have an ID
            user^.setId(Self.count);
        // assign the new user
        newNode^.user := user;
        newNode^.next := nil;
        // insert next element
        Self.tail^.next := newNode;
        Self.tail := newNode;

        Self.head^.next := Self.tail;

        //increment count
        if user^.getID() > Self.count then
            Self.count := user^.getID() + 1
        else
            Self.count := Self.count + 1;
        Result := True;
    end
    else
    begin
        //set user ID
        if user^.getID() = -1 then //if user does not have an ID
            user^.setId(Self.count);
        // assign the new user
        newNode^.user := user;
        newNode^.next := nil;
        // insert next element
        Self.tail^.next := newNode;
        Self.tail := newNode;
        //increment count
        if user^.getID() > Self.count then
            Self.count := user^.getID() + 1
        else
            Self.count := Self.count + 1;
        Result := True;
    end;
end;

procedure TLinkedList.uploadFile();
var
    JSONString: TStringList;
    Data: String;
    JSON: TJSONData;
    UsuariosArray: TJSONArray;
    UsuarioObj: TJSONObject;
    i: Integer;
    newUser: PUser;
    errors: Boolean;
    filePath: String;
begin
    errors := False;
    filePath := './usuarios.json';

    // read file
    JSONString := TStringList.Create;
    try
        JSONString.LoadFromFile(filePath);
        Data := JSONString.Text;
        try
            JSON := GetJSON(Data);
        except
            on E: Exception do
            begin
                WriteLn('Error: The file has an error, please check and try again');
                Exit;
            end;
        end;

        // Verify that "usuarios" exists
        if not (JSON.FindPath('usuarios') is TJSONArray) then
        begin
            WriteLn('Error: The file has an error, please check and try again');
            Exit;
        end;

        UsuariosArray := TJSONArray(JSON.FindPath('usuarios'));
        for i := 0 to UsuariosArray.Count - 1 do
        begin
            if not (UsuariosArray.Items[i] is TJSONObject) then
            begin
                WriteLn('Error: The file has an error, please check and try again');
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
                WriteLn('Error: The file has an error, please check and try again');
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
            Self.append(newUser); // <-- Add the new user to the list
        end;

    finally
        JSONString.Free;
        if Assigned(JSON) then
            JSON.Free;
        if errors then
            WriteLn('Warning: Some users were not added due to errors in their data (e.g., duplicate IDs or emails, invalid IDs). Please check the JSON file and try again.')
        else
            WriteLn('Success: All users were added successfully.');
    end;
end;

var
    usersList: PLinkedList;
begin
    New(usersList);
    usersList^ := TLinkedList.Create;
    usersList^.uploadFile();
    usersList^.print();
    usersList^.graph();
end.