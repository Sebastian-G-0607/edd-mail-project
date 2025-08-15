unit User;

{$mode objfpc}{$H+}

interface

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
begin
	TCircularLinkedList(Self.ContactList).add(user);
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
