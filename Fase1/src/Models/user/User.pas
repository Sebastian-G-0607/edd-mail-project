unit User;

{$mode objfpc}{$H+}

interface

// uses
// 	circularLinkedList, queue, stack;

type

    PUser = ^TUser;
	TUser = class
	private
		ID: Integer;
		UName: String;
		Username: String;
		Password: String;
		Number: String;
		// ContactList: TCircularLinkedList; // DTA como primitivo
		// ProgrammedEmails: TQueue;         // DTA como primitivo
		// Trash: TStack;                    // DTA como primitivo
	public
		Email: String;

		// user constructor
        constructor Create(ID_: Integer; Name_, Username_, Email_, Password_, Number_: String);
	end;

implementation

//Constructor implementation
constructor TUser.Create(ID_: Integer; Name_, Username_, Email_, Password_, Number_: String);
begin
    Self.ID := ID_;
    Self.UName := Name_;
    Self.Username := Username_;
    Self.Email := Email_;
    Self.Password := Password_;
    Self.Number := Number_;
end;

end.
