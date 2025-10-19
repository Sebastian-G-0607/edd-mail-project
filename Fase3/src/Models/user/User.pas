unit User;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Email, AVLTree, BTree, Draft, MerkleTree;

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
		EmailList: Pointer; // cast it: TDoublyLinkedList(EmailList).Add(@SomeEmail);
		Trash: Pointer; // cast it: TStack(Trash).push()
		Outbox: Pointer; // cast it: TQueue(Outbox).enqueue(@SomeEmail);
		Drafts: TAVLTree; // AVL tree to store drafts
		Favorites: TBTree; // B-Tree to store favorite emails
		Privates: TArrayOfEmails;
		Merkle_Privates: TMerkle;

	public
		// user constructor
        constructor Create(Name_, Username_, Email_, Password_, Number_: String);
        constructor Create(ID_: Integer; Name_, Username_, Email_, Password_, Number_: String);

		// utilities
		function isContact(mail: String): Boolean;
		function sendEmail(mail: PEmail; recipient: PUser): Boolean;
		function sendEmailToANonContact(mail: PEmail; recipient: PUser): Boolean;
		function checkPassword(pass: String): Boolean;
		procedure addContact(user: PUser);
		function addContactFromJSON(user: PUser): Boolean;
		procedure addToMerkle(AEmail: PEmail);

		// contact list methods (Circular linked list)
		function getFirstContact(): PUser;
		function getNextContact(current: PUser): PUser;
		function getPreviousContact(current: PUser): PUser;
		procedure deleteContact(user: PUser);

		// email list methods (Doubly linked list)
		procedure addEmailToList(mail: PEmail);
		function getEmailList(): PEmailArray;
		procedure deleteEmail(mail: PEmail);
		procedure sortEmails;
		procedure printEmails;

		// trash methods (Stack)
		function getTrash(): PEmailArray;
		procedure addToTrash(mail: PEmail);
		procedure popTrash;
		procedure emptyTrash;

		// outbox methods (Queue)
		procedure addToOutbox(mail: PEmail);
		procedure sendEmailsFromOutbox();
		function getOutbox(): PEmailArray;
		procedure sortOutbox();

		// drafts methods (AVL Tree)
		procedure addDraft(draft: TDraft);
		procedure removeDraft(draftID: Integer);
		function getDraft(draftID: Integer): TDraft;
		function preorderDrafts(): TArrayOfDrafts;
		function inorderDrafts(): TArrayOfDrafts;
		function postorderDrafts(): TArrayOfDrafts;

		// favorites methods (B-Tree)
		procedure addToFavorites(mail: PEmail);
		procedure removeFromFavorites(mailID: Integer);
		function searchInFavorites(mailID: Integer): Boolean;
		procedure printFavorites();
		function getFavoritesList(): TArrayOfEmails;
		
		// privates methods (Merkle Tree and Array of Emails)
		function addToPrivates(mail: PEmail): Boolean;
		function isInPrivates(mail: PEmail): Boolean;
		function getPrivates(): TArrayOfEmails;

		// reports methods
		procedure generateReports();

		// getters
		function getID(): Integer;
		function getName(): String;
		function getEmail(): String;
		function getUsername(): String;
		function getPassword(): String;
		function getNumber(): String;

		// setters
		procedure setId(ID_: Integer);
		procedure setName(Name_: String);
		procedure setEmail(Email_: String);
		procedure setUsername(Username_: String);
		procedure setPassword(Password_: String);
		procedure setNumber(Number_: String);
	end;	

implementation

uses
	CircularLinkedList, DoublyLinkedList, Stack, Queue, Globals;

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
	Self.EmailList := TDoublyLinkedList.Create; // Initialize the email list
	Self.Trash := TStack.Create; // Initialize the trash stack
	Self.Outbox := TQueue.Create; // Initialize the outbox queue
	Self.Drafts := TAVLTree.Create; // Initialize the drafts AVL tree
	Self.Favorites := TBTree.Create(5); // Initialize the favorites B-Tree with order 5
	Self.Merkle_Privates := TMerkle.Create; // Initialize the Merkle Tree for private emails
	SetLength(Self.Privates, 0);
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
	Self.EmailList := TDoublyLinkedList.Create; // Initialize the email list
	Self.Trash := TStack.Create; // Initialize the trash stack
	Self.Outbox := TQueue.Create; // Initialize the outbox queue
	Self.Drafts := TAVLTree.Create; // Initialize the drafts AVL tree
	Self.Favorites := TBTree.Create(5); // Initialize the favorites B-Tree with order 5
	Self.Merkle_Privates := TMerkle.Create; // Initialize the Merkle Tree for private emails
	SetLength(Self.Privates, 0);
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

function TUser.addContactFromJSON(user: PUser): Boolean;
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
			Exit(True);
		end
		else
		begin
			Exit(False);
		end;
	end
	else
	begin
		Exit(False);
	end;
	
end;

procedure TUser.addToMerkle(AEmail: PEmail);
begin
	Self.Merkle_Privates.Insert(AEmail);
end;

procedure TUser.deleteContact(user: PUser);
begin
	TCircularLinkedList(Self.ContactList).remove(user);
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

procedure TUser.addEmailToList(mail: PEmail);
begin
	if mail <> nil then
		TDoublyLinkedList(Self.EmailList).add(mail);
end;

function TUser.sendEmail(mail: PEmail; recipient: PUser): Boolean;
begin
	Result := False;
	//check if any of the pointers are nil:
	if (mail = nil) or (recipient = nil) then
	begin
		MessageDlg('Invalid email or recipient', mtError, [mbOK], 0);
		Exit;
	end;
	// check if users is in contacts
	if isContact(recipient^.getEmail()) then
	begin
		//check if subject or body are empty
		if (mail^.getSubject() = '') or (mail^.getBody() = '') then
		begin
			MessageDlg('Subject and body cannot be empty', mtError, [mbOK], 0);
			Exit;
		end;
		//add email to the recipient's email list
		recipient^.addEmailToList(mail);
		Result := True;
		Exit;
	end;
	MessageDlg('Recipient is not in your contact list', mtWarning, [mbOK], 0);
end;

function TUser.sendEmailToANonContact(mail: PEmail; recipient: PUser): Boolean;
begin
	Result := False;
	//check if any of the pointers are nil:
	if (mail = nil) or (recipient = nil) then Exit;
	
	//check if subject or body are empty
	if (mail^.getSubject() = '') or (mail^.getBody() = '') then Exit;

	//add email to the recipient's email list
	recipient^.addEmailToList(mail);
	Result := True;
end;

function TUser.checkPassword(pass: String): Boolean;
begin
	Result := (Self.Password = pass);
end;

function TUser.getEmailList(): PEmailArray;
begin
    Result := TDoublyLinkedList(Self.EmailList).toList();
end;

function TUser.getTrash(): PEmailArray;
begin
	Result := TStack(Self.Trash).toArray();
end;

procedure TUser.addToTrash(mail: PEmail);
begin
	TStack(Self.Trash).push(mail);
end;

function TUser.isContact(mail: String): Boolean;
begin
	if (TCircularLinkedList(Self.ContactList).includes(mail) <> nil) then
		begin
			Result := True;
			Exit;
		end;
	Result := False;
end;

procedure TUser.deleteEmail(mail: PEmail);
begin
	TDoublyLinkedList(Self.EmailList).remove(mail);
	// Add email to trash
	TStack(Self.Trash).push(mail);
end;

procedure TUser.popTrash;
begin
	TStack(Self.Trash).pop;
end;

procedure TUser.emptyTrash;
begin
	TStack(Self.Trash).empty();
end;

procedure TUser.addToOutbox(mail: PEmail);
begin
	if mail <> nil then
	begin
		if mail^.getDate() > Now() then
		begin
			if isContact(mail^.getRecipient()) and (mail^.getSubject() <> '') and (mail^.getBody() <> '') then
			begin
				if (mail^.getSubject() <> '') and (mail^.getBody() <> '') then
				begin
					TQueue(Self.Outbox).enqueue(mail);
					MessageDlg('Email scheduled successfully', mtInformation, [mbOK], 0);
					Exit;
				end
				else
				begin
					MessageDlg('Subject and body cannot be empty', mtError, [mbOK], 0);
					Exit;
				end;
			end
			else
			begin
				MessageDlg('Recipient is not in your contact list', mtWarning, [mbOK], 0);
				Exit;
			end;
		end
		else
		begin
			MessageDlg('Scheduled date must be in the future', mtError, [mbOK], 0);
			Exit;
		end;
	end;
end;

procedure TUser.sendEmailsFromOutbox();
var
	mail: PEmail;
	recipient: PUser;
begin
	while not TQueue(Self.Outbox).isEmpty() do
	begin
		mail := TQueue(Self.Outbox).dequeue();
		recipient := usersList^.includes(mail^.getRecipient());
		if (mail <> nil) and (recipient <> nil) then
			if Self.sendEmail(mail, recipient) then
				relationsMatrix^.insert(Self.getUsername(), recipient^.getUsername());
	end;
end;

function TUser.getOutbox(): PEmailArray;
begin
    Result := TQueue(Self.Outbox).toArray();
end;

procedure TUser.sortOutbox();
begin
	TQueue(Self.Outbox).sort();
end;

procedure TUser.addDraft(draft: TDraft);
begin
	Self.Drafts.Add(draft);
end;

procedure TUser.removeDraft(draftID: Integer);
begin
	Self.Drafts.Delete(draftID);
end;

function TUser.getDraft(draftID: Integer): TDraft;
begin
	Result := Self.Drafts.GetDraft(draftID);
end;

function TUser.preorderDrafts(): TArrayOfDrafts;
begin
	Result := Self.Drafts.Preorder();
end;

function TUser.inorderDrafts(): TArrayOfDrafts;
begin
	Result := Self.Drafts.Inorder();
end;

function TUser.postorderDrafts(): TArrayOfDrafts;
begin
	Result := Self.Drafts.Postorder();
end;

function TUser.addToPrivates(mail: PEmail): Boolean;
begin
	Result := False;
	if mail <> nil then
	begin
		if isInPrivates(mail) then Exit;
		SetLength(Self.Privates, Length(Self.Privates) + 1);
		Self.Privates[High(Self.Privates)] := mail;
		Result := True;
	end;
end;

function TUser.isInPrivates(mail: PEmail): Boolean;
var
	i: Integer;
begin
	for i := 0 to High(Self.Privates) do
	begin
		if Self.Privates[i] = mail then
		begin
			Exit(True);
		end;
	end;
	Exit(False);
end;

function TUser.getPrivates(): TArrayOfEmails;
begin
	Result := Self.Privates;
end;

procedure TUser.addToFavorites(mail: PEmail);
begin
	if mail <> nil then
		Self.Favorites.Insert(mail);
end;

procedure TUser.removeFromFavorites(mailID: Integer);
begin
	Self.Favorites.Remove(mailID);
end;

procedure TUser.printFavorites();
begin
	Self.Favorites.Traverse();
end;

function TUser.getFavoritesList(): TArrayOfEmails;
begin
	Result := Self.Favorites.TraverseToArray();
end;

function TUser.searchInFavorites(mailID: Integer): Boolean;
begin
	Result := Self.Favorites.Search(mailID);
end;

procedure TUser.generateReports();
begin
	TDoublyLinkedList(Self.EmailList).graph(Self.Username);
	TCircularLinkedList(Self.ContactList).graph(Self.Username);
	TStack(Self.Trash).graph(Self.Username);
	TQueue(Self.Outbox).graph(Self.Username);
	Self.Drafts.GenDot(Self.Username);
	Self.Favorites.GenDot(Self.Username);
	Self.Favorites.Traverse();
	Self.Merkle_Privates.GenDot(Self.Username);
end;

procedure TUser.printEmails;
begin
	TDoublyLinkedList(Self.EmailList).print();
end;

procedure TUser.sortEmails;
begin
	TDoublyLinkedList(Self.EmailList).sortAlphabetically();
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
end.
