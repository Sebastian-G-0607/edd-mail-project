unit Email;

{$mode objfpc}{$H+}

interface

// uses
//

type

    PEmail = ^TEmail;
    TEmail = class
    private
        ID: string;
        Sender: string;
        Recipient: string;
        State: Boolean;
        // Scheduled: TDateTime;
        Subject: String;
        Date: TDateTime;
        Body: String;
    public
        //constructor whithout date
        procedure Create(Sender_, Recipient_, Subject_, Body_: String);
        //constructor for scheduled emails
        procedure Create(Sender_, Recipient_, Subject_, Body_: String; Date_: TDateTime);
        //getters and setters
        function getID(): string;
        function getSender(): string;
        function getRecipient(): string;
        function getState(): Boolean;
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

procedure TEmail.Create(Sender_, Recipient_, Subject_, Body_: String);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Body := Body_;
    Self.Date := Now;
    Self.State := False;
end;

procedure TEmail.Create(Sender_, Recipient_, Subject_, Body_: String; Date_: TDateTime);
begin
    Self.Sender := Sender_;
    Self.Recipient := Recipient_;
    Self.Subject := Subject_;
    Self.Body := Body_;
    Self.Date := Date_;
    Self.State := False;
end;
