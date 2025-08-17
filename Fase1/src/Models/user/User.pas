unit User;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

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
		ContactList: Pointer; // cast it: TCircularLinkedList(ContactList).Add(@SomeUser);
	public

		// user constructor
        constructor Create(Name_, Username_, Email_, Password_, Number_: String);
        constructor Create(ID_: Integer; Name_, Username_, Email_, Password_, Number_: String);
		procedure addContact(user: PUser);
		function getFirstContact(): PUser;
		function getNextContact(current: PUser): PUser;
		function getPreviousContact(current: PUser): PUser;
		procedure printContacts;

		// getters and setters
		function getID(): Integer;
		function getName(): String;
		function getEmail(): String;
		function getUsername(): String;
		function getPassword(): String;
		function getNumber(): String;
		procedure setId(ID_: Integer);
		procedure setName(Name_: String);
		procedure setEmail(Email_: String);
		procedure setUsername(Username_: String);
		procedure setPassword(Password_: String);
		procedure setNumber(Number_: String);
	end;

implementation

uses
	CircularLinkedList;

//Constructor implementation
constructor TUser.Create(Name_, Username_, Email_, Password_, Number_: String);
begin
	Self.ID := -1; // Assign default value
    Self.Name := Name_;
    Self.Username := Username_;
    Self.Email := Email_;
    Self.Password := Password_;
    Self.Number := Number_;
	Self.ContactList := TCircularLinkedList.Create; 
end;

constructor TUser.Create(ID_: Integer; Name_, Username_, Email_, Password_, Number_: String);
begin
	Self.ID := ID_;
    Self.Name := Name_;
    Self.Username := Username_;
    Self.Email := Email_;
    Self.Password := Password_;
    Self.Number := Number_;
	// Initialize the contact list
	Self.ContactList := TCircularLinkedList.Create; 
end;

procedure TUser.addContact(user: PUser);
var
	temporalEmail: String;
	temporalUser: PUser;
begin
	temporalEmail := user^.getEmail();
	temporalUser := TCircularLinkedList(Self.ContactList).includes(temporalEmail);
	// Check if the email is not the same as the user's email
	if temporalEmail <> Self.Email then
	begin
		if temporalUser = nil then
		begin
			TCircularLinkedList(Self.ContactList).add(user);
			MessageDlg('Contact added successfully', mtInformation, [mbOK], 0);
			Exit;
		end
		else
		begin
			MessageDlg('Contact already exists', mtWarning, [mbOK], 0);
			Exit;
		end;
	end
	else
	begin
		MessageDlg('You cannot add yourself as a contact', mtWarning, [mbOK], 0);
		Exit;		
	end;
	
end;

function TUser.getFirstContact(): PUser;
begin
	Result := TCircularLinkedList(Self.ContactList).getFirst();
end;

function TUser.getNextContact(current: PUser): PUser;
begin
	Result := TCircularLinkedList(Self.ContactList).getNext(current);
end;

function TUser.getPreviousContact(current: PUser): PUser;
begin
	Result := TCircularLinkedList(Self.ContactList).getPrevious(current);
end;

procedure TUser.printContacts;
begin
	TCircularLinkedList(Self.ContactList).print();
end;

//getters and setters implementation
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

procedure TUser.setId(ID_: Integer);
begin
    Self.ID := ID_;
end;

procedure TUser.setName(Name_: String);
begin
    Self.Name := Name_;
end;

procedure TUser.setEmail(Email_: String);
begin
    Self.Email := Email_;
end;

procedure TUser.setUsername(Username_: String);
begin
    Self.Username := Username_;
end;

procedure TUser.setPassword(Password_: String);
begin
    Self.Password := Password_;
end;

procedure TUser.setNumber(Number_: String);
begin
    Self.Number := Number_;
end;

end.
