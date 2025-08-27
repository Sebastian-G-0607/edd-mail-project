Program DoublyLinkedList;

{$mode objfpc}{$H+}

uses
    Classes, SysUtils, Process, fpjson, jsonparser;

type
    //email definition
    PEmail = ^TEmail;
    TEmail = class
    private
        ID: string;
        Sender: string;
        Recipient: string;
        State: String;
        Scheduled: String;
        Subject: String;
        Date: TDateTime;
        Body: String;
    public
        //constructor for scheduled emails
        constructor Create(ID_, Sender_, Recipient_, Scheduled_, State_, Subject_, Body_: String; Date_: TDateTime);
        //getters and setters
        function getID(): string;
        function getSender(): string;
        function getRecipient(): string;
        function getState(): String;
        function getScheduled(): String;
        function getSubject(): String;
        function getDate(): TDateTime;
        function getBody(): String;
        procedure setID(ID_: string);
        procedure setSender(Sender_: string);
        procedure setRecipient(Recipient_: string);
        procedure setState(State_: String);
        procedure setSubject(Subject_: String);
        procedure setDate(Date_: TDateTime);
        procedure setBody(Body_: String);
    end;

    // list node definition
    PNode = ^TNode;
    TNode = record
        email: PEmail;
        next: PNode;
        previous: PNode;
    end;

    // doubly linked list definition
    PDoublyLinkedList = ^TDoublyLinkedList;
    TDoublyLinkedList = class
    private
        head: PNode;
        tail: PNode;
        size: Integer;
    public
        constructor Create;
        procedure add(mail: PEmail);
        procedure graph(username: string);
        procedure print;
    end;

    PUser = ^TUser;
    TUser = class
	private
		ID: Integer;
		Name: String;
		Email: String;
		Username: String;
		Password: String;
		Number: String;
        EmailList: PDoublyLinkedList;
    public
        constructor Create(id_: Integer; name_, email_, username_, password_, number_: String);
        function getID(): Integer;
        function getName(): String;
        function getEmail(): String;
        function getUsername(): String;
        function getPassword(): String;
        function getNumber(): String;
        procedure setId(id_: Integer);
        procedure addEmail(email_: PEmail);
        procedure graphEmails();
    end;

//getters and setters for emails
constructor TEmail.Create(ID_, Sender_, Recipient_, Scheduled_, State_, Subject_, Body_: String; Date_: TDateTime);
begin
    Self.ID := ID_;
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Scheduled := Scheduled_;
    Self.State := State_;
    Self.Body := Body_;
    Self.Date := Date_;
end;

function TEmail.getID(): string;
begin
    Result := Self.ID;
end;

function TEmail.getSender(): string;
begin
    Result := Self.Sender;
end;

function TEmail.getRecipient(): string;
begin
    Result := Self.Recipient;
end;

function TEmail.getState(): String;
begin
    Result := Self.State;
end;

function TEmail.getScheduled(): String;
begin
    Result := Self.Scheduled;
end;

function TEmail.getSubject(): String;
begin
    Result := Self.Subject;
end;

function TEmail.getDate(): TDateTime;
begin
    Result := Self.Date;
end;

function TEmail.getBody(): String;
begin
    Result := Self.Body;
end;

procedure TEmail.setID(ID_: string);
begin
    Self.ID := ID_;
end;

procedure TEmail.setSender(Sender_: string);
begin
    Self.Sender := Sender_;
end;

procedure TEmail.setRecipient(Recipient_: string);
begin
    Self.Recipient := Recipient_;
end;

procedure TEmail.setState(State_: String);
begin
    Self.State := State_;
end;

procedure TEmail.setSubject(Subject_: String);
begin
    Self.Subject := Subject_;
end;

procedure TEmail.setDate(Date_: TDateTime);
begin
    Self.Date := Date_;
end;

procedure TEmail.setBody(Body_: String);
begin
    Self.Body := Body_;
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
    New(Self.EmailList);
    Self.EmailList^ := TDoublyLinkedList.Create;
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

procedure TUser.addEmail(email_: PEmail);
begin
    Self.EmailList^.add(email_);
end;

procedure TUser.graphEmails();
begin
    Self.EmailList^.graph(Self.Username);
end;

constructor TDoublyLinkedList.Create;
begin
    Self.head := nil;
    Self.tail := nil;
    Self.size := 0;
end;

procedure TDoublyLinkedList.add(mail: PEmail);
var
    newNode: PNode;
begin
    New(newNode);
    //case: size 0
    if Self.size = 0 then
    begin
        //define node
        newNode^.email := mail;
        newNode^.previous := nil;
        newNode^.next := nil;
        //set head and tail
        Self.head := newNode;
        Self.tail := newNode;
        Self.size := Self.size + 1;
    end
    //case: size >= 1
    else
    begin
        //define node
        newNode^.email := mail;
        newNode^.previous := Self.tail;
        newNode^.next := nil;
        //set head and tail
        Self.tail^.next := newNode;
        Self.tail := newNode;
        Self.size := Self.size + 1;
    end;
end;

procedure TDoublyLinkedList.print();
var
    current: PNode;
begin
    current := Self.head;
    WriteLn('Printing received emails');
    while current <> nil do
    begin
        // Print email details
        WriteLn('ID: ', current^.email^.getID());
        Writeln('From: ', current^.email^.getSender());
        Writeln('To: ', current^.email^.getRecipient());
        Writeln('Subject: ', current^.email^.getSubject());
        Writeln('Message: ', current^.email^.getBody());
        Writeln('-----------------------');
        current := current^.next;
    end;
end;

procedure TDoublyLinkedList.graph(username: string);
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    actual: PNode;
    nodeStr: String;
    basePath: String;
    nodeName: String;
    nodeInfo: String;
begin
    basePath := ExtractFilePath(ParamStr(0)) + 'Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        WriteLn('Error: Could not create directory: ' + basePath);
        Exit;
    end;

    filePath := basePath + 'doubly_linked_list_inbox' + username +'.dot';
    svgFilePath := basePath + 'doubly_linked_list_inbox' + username +'.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph G {');
    Writeln(dotFile, '    rankdir=LR;');
    Writeln(dotFile, '    label="Doubly Linked List";');
    Writeln(dotFile, '    labelloc="t";');
    Writeln(dotFile, '    node [shape=record, style=filled, fillcolor=lemonchiffon];');

    // defining nodes - using concatenation of strings
    actual := Self.head;
    while actual <> nil do
    begin
        nodeInfo := 'ID: ' + actual^.email^.getID() + '\n' +
                    'From: ' + actual^.email^.getSender() + '\n' +
                    'To: ' + actual^.email^.getRecipient() + '\n' +
                    'State: ' + actual^.email^.getState() + '\n' +
                    'Scheduled: ' + actual^.email^.getScheduled() + '\n' +
                    'Subject: ' + actual^.email^.getSubject() + '\n' +
                    'Date: ' + DateTimeToStr(actual^.email^.getDate()) + '\n' +
                    'Body: ' + actual^.email^.getBody();
        nodeName := 'node' + actual^.email^.getID();
        nodeStr := '    ' + nodeName + ' [label="{<prev> | <data> ' + nodeInfo + ' | <next>}"];';
        Writeln(dotFile, nodeStr);
        actual := actual^.next;
    end;

    // define connections
    actual := Self.head;
    while actual <> nil do
    begin
        nodeName := 'node' + actual^.email^.getID();
        // arrow to next node
        if actual^.next <> nil then
            Writeln(dotFile, '    ' + nodeName + ':next -> node' + actual^.next^.email^.getID() + ':prev;');
        // arrow to previous node
        if actual^.previous <> nil then
            Writeln(dotFile, '    ' + nodeName + ':prev -> node' + actual^.previous^.email^.getID() + ':next;');
        actual := actual^.next;
    end;

    Writeln(dotFile, '}');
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
        AProcess.CommandLine := 'sh -c "xdg-open ' + svgFilePath + ' > /dev/null 2>&1 &"';
        AProcess.Options := [poWaitOnExit];
        AProcess.Execute;
    finally
        AProcess.Free;
    end;
end;

var
    user1, user2, user3: PUser;
    tempEmail: PEmail;
    i: Integer;
begin
    New(user1);
    user1^ := TUser.Create(1, 'John Doe', 'john@example.com', 'johndoe', 'password123', '123-456-7890');
    New(user2);
    user2^ := TUser.Create(2, 'Jane Smith', 'jane@example.com', 'janesmith', 'password456', '987-654-3210');
    New(user3);
    user3^ := TUser.Create(3, 'Alice Johnson', 'alice@example.com', 'alicejohnson', 'password789', '555-555-5555');
    
    //constructor Create(ID_, Sender_, Recipient_, Scheduled_, State_, Subject_, Body_: String; Date_: TDateTime);
    for i := 1 to 3 do
    begin
        New(tempEmail);
        tempEmail^ := TEmail.Create(IntToStr(i), 'sender' + IntToStr(i) + '@example.com', user1^.getEmail(), 'no', 'Leído', 'Subject ' + IntToStr(i), 'Body of email ' + IntToStr(i), Now);
        user1^.addEmail(tempEmail);
    end;

    for i := 1 to 3 do
    begin
        New(tempEmail);
        tempEmail^ := TEmail.Create(IntToStr(i), 'NewSender' + IntToStr(i) + '@example.com', user2^.getEmail(), 'Sí', 'No leído', 'Subject new ' + IntToStr(i), 'Body of email new' + IntToStr(i), Now);
        user2^.addEmail(tempEmail);
    end;

    for i := 1 to 3 do
    begin
        New(tempEmail);
        tempEmail^ := TEmail.Create(IntToStr(i), 'AnotherSender' + IntToStr(i) + '@example.com', user3^.getEmail(), 'Sí', 'No leído', 'Subject new ' + IntToStr(i), 'Body of another email new' + IntToStr(i), Now);
        user3^.addEmail(tempEmail);
    end;

    user1^.graphEmails;
    user2^.graphEmails;
    user3^.graphEmails;
end.