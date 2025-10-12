unit Email;

{$mode objfpc}{$H+}

interface


uses
    SysUtils;

type
    PEmail = ^TEmail;

    TArrayOfEmails = array of PEmail;
    PEmailArray = array of PEmail;

    TEmail = class
    private
        ID: string;
        Sender: string;
        Recipient: string;
        State: Boolean;
        Scheduled: Boolean;
        Subject: String;
        Date: TDateTime;
        Body: String;
    public
        //constructor without date
        constructor Create(Sender_, Recipient_, Subject_, Body_: String);
        //constructor for scheduled emails
        constructor Create(Sender_, Recipient_, Subject_, Body_: String; Date_: TDateTime);
        //constructor for json emails
        constructor Create(Sender_, Recipient_, Subject_, Body_: String; State_: Boolean; Date_: TDateTime);

        // get formatted email
        function toString(): String;

        //getters and setters
        function getID(): string;
        function getIntegerID(): Integer;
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
        procedure setState(State_: Boolean);
        procedure setSubject(Subject_: String);
        procedure setDate(Date_: TDateTime);
        procedure setBody(Body_: String);
    end;

function GetIDCounter(): Integer;
procedure setIDCounter(value: Integer);

implementation

var
    IDCounter: Integer = 0;

function GetIDCounter(): Integer;
begin
    Result := IDCounter;
end;

procedure setIDCounter(value: Integer);
begin
    IDCounter := value;
end;

constructor TEmail.Create(Sender_, Recipient_, Subject_, Body_: String; Date_: TDateTime);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Scheduled := True;
    Self.Body := Body_;
    Self.Date := Date_;
    Self.State := False;
    Inc(IDCounter);
    Self.ID := IntToStr(IDCounter);
end;

constructor TEmail.Create(Sender_, Recipient_, Subject_, Body_: String; State_: Boolean; Date_: TDateTime);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Body := Body_;
    Self.State := State_;
    Self.Date := Date_;
    Self.Scheduled := False;
    Inc(IDCounter);
    Self.ID := IntToStr(IDCounter);
end;

constructor TEmail.Create(Sender_, Recipient_, Subject_, Body_: String);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Scheduled := False;
    Self.Body := Body_;
    Self.Date := Now;
    Self.State := False;
    Inc(IDCounter);
    Self.ID := IntToStr(IDCounter);
end;

function TEmail.toString(): String;
begin
    Result := 'ID: ' + Self.ID + '\n' +
              'From: ' + Self.Sender + '\n' +
              'State: ' + Self.getState() + '\n' +
              'Subject: ' + Self.Subject + '\n' +
              'Date: ' + DateTimeToStr(Self.Date) + '\n' +
              'Body: ' + Self.Body + '\n';
end;


function TEmail.getID(): string;
begin
    Result := Self.ID;
end;

function TEmail.getIntegerID(): Integer;
begin
    Result := StrToInt(Self.ID);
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
    if Self.State then
        Result := 'Read'
    else
        Result := 'Unread';
end;

function TEmail.getScheduled(): String;
begin
    if Self.Scheduled then
        Result := 'Yes'
    else
        Result := 'No';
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

procedure TEmail.setState(State_: Boolean);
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

end.