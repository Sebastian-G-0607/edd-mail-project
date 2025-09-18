unit Draft;

{$mode objfpc}{$H+}

interface

uses
    SysUtils;

type
    TDraft = class
    private
        ID: Integer;
        Sender: string;
        Recipient: string;
        Subject: String;
        Body: String;
    public
        constructor Create(Sender_, Recipient_, Subject_, Body_: String);

        // get formatted draft
        function toString(): String;

        //getters and setters
        function getID(): Integer;
        function getSender(): string;
        function getRecipient(): string;
        function getSubject(): String;
        function getBody(): String;
        procedure setID(ID_: Integer);
        procedure setSender(Sender_: string);
        procedure setRecipient(Recipient_: string);
        procedure setSubject(Subject_: String);
        procedure setBody(Body_: String);
    end;

implementation

var
    IDCounter: Integer = 0;

constructor TDraft.Create(Sender_, Recipient_, Subject_, Body_: String);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Body := Body_;
    Inc(IDCounter);
    Self.ID := IDCounter;
end;

function TDraft.toString(): String;
begin
    Result := 'ID: ' + IntToStr(Self.ID) + '\n' +
              'From: ' + Self.Sender + '\n' +
              'To: ' + Self.Recipient + '\n' +
              'Subject: ' + Self.Subject + '\n' +
              'Body: ' + Self.Body + '\n';
end;

function TDraft.getID(): Integer;
begin
    Result := Self.ID;
end;

function TDraft.getSender(): string;
begin
    Result := Self.Sender;
end;

function TDraft.getRecipient(): string;
begin
    Result := Self.Recipient;
end;

function TDraft.getSubject(): String;
begin
    Result := Self.Subject;
end;

function TDraft.getBody(): String;
begin
    Result := Self.Body;
end;

procedure TDraft.setID(ID_: Integer);
begin
    Self.ID := ID_;
end;

procedure TDraft.setSender(Sender_: string);
begin
    Self.Sender := Sender_;
end;

procedure TDraft.setRecipient(Recipient_: string);
begin
    Self.Recipient := Recipient_;
end;

procedure TDraft.setSubject(Subject_: String);
begin
    Self.Subject := Subject_;
end;

procedure TDraft.setBody(Body_: String);
begin
    Self.Body := Body_;
end;

end.