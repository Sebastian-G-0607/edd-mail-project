program bst_user;

{$mode objfpc}

uses
    Classes, SysUtils, fpjson, jsonparser;

// types
type
    TUser = class
        id: Integer;
        first_name: String;
        last_name: String;
        email: String;
        function getData(): String;
    end;

    //bst node definition
    TNode = class
    private
        key: Integer;
        user: TUser;
        left, right: TNode;
    public
        constructor Create(aKey: Integer; aUser: TUser);
    end;

    //bst class
    TBST = class
    private
        root: TNode;
    public
        constructor Create();
        procedure insert(id: Integer; user: TUser); overload;
        procedure insert(id: Integer; user: TUser; parent: TNode); overload;
        procedure print(node: TNode);
        procedure GenDot(); overload;
        procedure GenDot(tmp: TNode); overload;
        procedure GenDotWithAllData(); overload;
        procedure GenDotWithAllData(tmp: TNode); overload;
        procedure LoadFile();
    end;

function TUser.getData(): String;
        begin
            Result := 'ID: ' + IntToStr(id) + LineEnding +
                    'Name: ' + first_name + LineEnding +
                    'Last Name: ' + last_name + LineEnding +
                    'Email: ' + email;
        end;

constructor TNode.Create(aKey: Integer; aUser: TUser);
begin
    Self.key := aKey;
    Self.user := aUser;
    Self.left := nil;
    Self.right := nil;
end;

constructor TBST.Create();
begin
    Self.root := nil;
end;

procedure TBST.insert(id: Integer; user: TUser; parent: TNode);
begin
    // id is smaller
    if id < parent.key then
    begin
        if parent.left <> nil then
        begin
            insert(id, user, parent.left)
        end
        else
        begin
            parent.left := TNode.Create(id, user);
        end;
    end
    // id is greater
    else
    begin
        if parent.right <> nil then
        begin
            insert(id, user, parent.right);
        end
        else
        begin
            parent.right := TNode.Create(id, user);
        end;
    end;
end;

procedure TBST.insert(id: Integer; user: TUser);
begin
    if Self.root <> nil then
    begin
        insert(id, user, Self.root);
    end
    else
        Self.root := TNode.Create(id, user);
end;

procedure TBST.print(node: TNode);
begin
    // pre-order traversal
    if node <> nil then
        Writeln('ID: ' + IntToStr(node.key) + ' --- User: ' + node.user.getData());
    if node.left <> nil then
        print(node.left);
    if node.right <> nil then
        print(node.right);
end;

procedure TBST.GenDot();
begin
    Writeln('graph BSTree {');
    Writeln('    node [shape=circle];');
    GenDot(self.root);
    Writeln('}');
end;

procedure TBST.GenDot(tmp: TNode);
begin
    if tmp <> nil then
    begin
        if tmp.left <> nil then
        begin
            Writeln('    "', tmp.user.id, '" -- "', tmp.left.user.id, '";');
        end;
        if tmp.right <> nil then 
        begin
            Writeln('    "', tmp.user.id, '" -- "', tmp.right.user.id, '";');
        end;
        GenDot(tmp.left);
        GenDot(tmp.right);
    end;
end;

procedure TBST.GenDotWithAllData();
begin
    Writeln('graph BSTree {');
    Writeln('    node [shape=circle];');
    GenDotWithAllData(self.root);
    Writeln('}');
end;

procedure TBST.GenDotWithAllData(tmp: TNode);
begin
    if tmp <> nil then
    begin
        if tmp.left <> nil then
        begin
            Writeln('    "', tmp.user.getData, '" -- "', tmp.left.user.getData, '";');
        end;
        if tmp.right <> nil then 
        begin
            Writeln('    "', tmp.user.getData, '" -- "', tmp.right.user.getData, '";');
        end;
        GenDotWithAllData(tmp.left);
        GenDotWithAllData(tmp.right);
    end;
end;

procedure TBST.LoadFile();
var
    currentUser: TUser;
begin
    // Usuario 1
    currentUser := TUser.Create;
    currentUser.id := 35;
    currentUser.first_name := 'Chicky';
    currentUser.last_name := 'Egle of Germany';
    currentUser.email := 'cegleofgermany0@paginegialle.it';
    Self.insert(currentUser.id, currentUser);

    // Usuario 2
    currentUser := TUser.Create;
    currentUser.id := 60;
    currentUser.first_name := 'Norine';
    currentUser.last_name := 'Sindle';
    currentUser.email := 'nsindle1@wp.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 3
    currentUser := TUser.Create;
    currentUser.id := 22;
    currentUser.first_name := 'Elane';
    currentUser.last_name := 'Antonik';
    currentUser.email := 'eantonik2@army.mil';
    Self.insert(currentUser.id, currentUser);

    // Usuario 4
    currentUser := TUser.Create;
    currentUser.id := 16;
    currentUser.first_name := 'Thomasa';
    currentUser.last_name := 'Olphert';
    currentUser.email := 'tolphert3@senate.gov';
    Self.insert(currentUser.id, currentUser);

    // Usuario 5
    currentUser := TUser.Create;
    currentUser.id := 50;
    currentUser.first_name := 'Linzy';
    currentUser.last_name := 'Kerne';
    currentUser.email := 'lkerne4@globo.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 6
    currentUser := TUser.Create;
    currentUser.id := 13;
    currentUser.first_name := 'Tamas';
    currentUser.last_name := 'Hedney';
    currentUser.email := 'thedney5@deliciousdays.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 7
    currentUser := TUser.Create;
    currentUser.id := 49;
    currentUser.first_name := 'Carrissa';
    currentUser.last_name := 'Elwyn';
    currentUser.email := 'celwyn6@uol.com.br';
    Self.insert(currentUser.id, currentUser);

    // Usuario 8
    currentUser := TUser.Create;
    currentUser.id := 43;
    currentUser.first_name := 'Lexine';
    currentUser.last_name := 'Dempsey';
    currentUser.email := 'ldempsey7@pcworld.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 9
    currentUser := TUser.Create;
    currentUser.id := 23;
    currentUser.first_name := 'Kennedy';
    currentUser.last_name := 'Beedham';
    currentUser.email := 'kbeedham8@jimdo.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 10
    currentUser := TUser.Create;
    currentUser.id := 19;
    currentUser.first_name := 'Saxe';
    currentUser.last_name := 'Spencelayh';
    currentUser.email := 'sspencelayh9@xrea.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 11
    currentUser := TUser.Create;
    currentUser.id := 1;
    currentUser.first_name := 'Stanton';
    currentUser.last_name := 'Whiston';
    currentUser.email := 'swhistona@amazon.de';
    Self.insert(currentUser.id, currentUser);

    // Usuario 12
    currentUser := TUser.Create;
    currentUser.id := 82;
    currentUser.first_name := 'Lyndell';
    currentUser.last_name := 'Jeune';
    currentUser.email := 'ljeuneb@meetup.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 13
    currentUser := TUser.Create;
    currentUser.id := 28;
    currentUser.first_name := 'Enoch';
    currentUser.last_name := 'Flanders';
    currentUser.email := 'eflandersc@alexa.com';
    Self.insert(currentUser.id, currentUser);

    // Usuario 14
    currentUser := TUser.Create;
    currentUser.id := 30;
    currentUser.first_name := 'Ramsay';
    currentUser.last_name := 'Dallin';
    currentUser.email := 'rdallind@imageshack.us';
    Self.insert(currentUser.id, currentUser);

    // Usuario 15
    currentUser := TUser.Create;
    currentUser.id := 14;
    currentUser.first_name := 'Elwood';
    currentUser.last_name := 'Corwood';
    currentUser.email := 'ecorwoode@dagondesign.com';
    Self.insert(currentUser.id, currentUser);
end;


//main
var
    tempUser: TUser;
    bst: TBST;

begin
    bst := TBST.Create();

    bst.LoadFile();

    Writeln('BST With IDs only:');
    bst.GenDot();

    Writeln('BST With All User Data:');
    bst.GenDotWithAllData();
end.