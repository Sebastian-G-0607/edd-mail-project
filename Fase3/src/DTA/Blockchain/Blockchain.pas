unit Blockchain;

{$mode objfpc}{$H+}

interface

uses
    Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Process, fpjson, jsonparser, sha1, Email;

type

    TBlock = class             // block in the blockchain
    public
        Index: Integer;
        Timestamp: TDateTime;
        Data: PEmail;
        PreviousHash: string;
        Nonce: Integer;
        Hash: string;
        constructor Create(AIndex: Integer; AData: PEmail; APrevHash: string);
        function CalcularHash: string;
        procedure Minar(Dificultad: Integer);
    end;

    TBlockChain = class       // the blockchain itself
    private
        FChain: TList;
        function GetUltimoBloque: TBlock;
    public
        constructor Create;
        destructor Destroy; override;
        procedure AgregarBloque(AData: PEmail);
        procedure MostrarCadena;
        function GenerarDOT: string;
    end;

implementation

// uses to hash the string sha 256
function HashString(const Texto: string): string;
var
    JSON: TJSONObject;
    Digest: TSHA1Digest;
    i: Integer;
begin
    JSON := TJSONObject.Create;
    try
        JSON.Add('Data', Texto);
        Digest := SHA1String(JSON.AsJSON);
        Result := '';
        for i := 0 to High(Digest) do
            Result := Result + LowerCase(IntToHex(Digest[i], 2));
    finally
        JSON.Free;
    end;
end;

{ TBlock }

constructor TBlock.Create(AIndex: Integer; AData: PEmail; APrevHash: string);
begin
    Index := AIndex;
    Timestamp := Now;
    Data := AData;
    PreviousHash := APrevHash;
    Nonce := 0;
    Hash := CalcularHash;
end;

function TBlock.CalcularHash: string;
var
    InputStr: string;
begin
    InputStr := IntToStr(Index) + DateTimeToStr(Timestamp) +
                Data^.getID + Data^.getSubject +
                IntToStr(Nonce) + PreviousHash;
    Result := HashString(InputStr);
end;

// Prueba de trabajo: iterar Nonce hasta cumplir dificultad (hash empieza con N ceros)
procedure TBlock.Minar(Dificultad: Integer);
var
    Prefijo: string;
begin
    Prefijo := StringOfChar('0', Dificultad);           // Dificultad = número de ceros al inicio
    Nonce := 0;                                         // iniciar Nonce en 0
    Hash := CalcularHash;                               // calcular hash inicial
    while Copy(Hash, 1, Dificultad) <> Prefijo do       // mientras que los primeros 'Dificultad' caracteres no sean ceros
    begin
        Inc(Nonce);                                     // incrementar Nonce
        Hash := CalcularHash;                           // recalcular hash
    end;
end;

{ TBlockchain }


// generar DOT
function TBlockchain.GenerarDOT: string;
var
    dotFile: TextFile;
    filePath: String;
    svgFilePath: String;
    AProcess: TProcess;
    basePath: String;
    I: Integer;
    Bloque: TBlock;
    HashShort, PrevHashShort: string;
begin
    basePath := ExtractFilePath(Application.ExeName) + '../Root-Reportes/';    // Ensure the directory exists
    WriteLn('Base path: ', basePath);

    if not ForceDirectories(basePath) then
    begin
        MessageDlg('Error', 'Could not create directory: ' + basePath, mtError, [mbOK], 0);
        Exit;
    end;

    filePath := basePath + 'Blockchain.dot';
    svgFilePath := basePath + 'Blockchain.svg';
    AssignFile(dotFile, filePath);
    Rewrite(dotFile);

    // beginning of dot file
    Writeln(dotFile, 'digraph Blockchain {');
    Writeln(dotFile, '    node [shape=box, style=filled, color=lightblue, fontsize=10, margin=0.2, width=3];');
    Writeln(dotFile, '    labelloc = "t";');
    Writeln(dotFile, '    label = "Blockchain (Emails)";');

    // Definir nodos
    for I := 0 to FChain.Count - 1 do
    begin
        Bloque := TBlock(FChain[I]);
        HashShort := Copy(Bloque.Hash, 1, 15) + '...';
        PrevHashShort := Copy(Bloque.PreviousHash, 1, 15) + '...';

        Writeln(dotFile, Format(
            '  Block%d [label="Index: %d\nTimestamp: %s\nId Correo: %s\nAsunto: %s\nNonce: %d\nHash: %s\nPrevHash: %s"];',
            [Bloque.Index, Bloque.Index, DateTimeToStr(Bloque.Timestamp),
            Bloque.Data^.getID, Bloque.Data^.getSubject, Bloque.Nonce, HashShort, PrevHashShort]
        ));
    end;

    // Enlaces entre bloques
    for I := 1 to FChain.Count - 1 do
        Writeln(dotFile, Format('  Block%d -> Block%d;', [I-1, I]));

    Writeln(dotFile, '}'); // end of dot file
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

constructor TBlockchain.Create;
var
    GenesisCorreo: PEmail;
    GenesisBlock: TBlock;
begin
    New(GenesisCorreo);
    FChain := TList.Create;
    GenesisCorreo^ := TEmail.Create('root', 'root', 'Genesis Block', 'This is the genesis block');
    GenesisBlock := TBlock.Create(0, GenesisCorreo, '0000');
    FChain.Add(GenesisBlock);
end;

destructor TBlockchain.Destroy;
var
    I: Integer;
begin
    for I := 0 to FChain.Count - 1 do
        TObject(FChain[I]).Free;
    FChain.Free;
    inherited;
end;

function TBlockchain.GetUltimoBloque: TBlock;
begin
    Result := TBlock(FChain[FChain.Count - 1]);
end;

procedure TBlockchain.AgregarBloque(AData: PEmail);
var
    Ultimo: TBlock;
    Nuevo: TBlock;
begin
    Ultimo := GetUltimoBloque;
    Nuevo := TBlock.Create(FChain.Count, AData, Ultimo.Hash);
    Nuevo.Minar(4); // Dificultad 4: hash inicia con 4 ceros
    FChain.Add(Nuevo);
end;

procedure TBlockchain.MostrarCadena;
var
    I: Integer;
    Bloque: TBlock;
begin
    for I := 0 to FChain.Count - 1 do
    begin
        Bloque := TBlock(FChain[I]);
        Writeln('------- BLOQUE -------');
        Writeln('Index: ', Bloque.Index);
        Writeln('Timestamp: ', DateTimeToStr(Bloque.Timestamp));
        Writeln('Id Correo: ', Bloque.Data^.getID);
        Writeln('Asunto: ', Bloque.Data^.getSubject);
        Writeln('Nonce: ', Bloque.Nonce);
        Writeln('Hash: ', Bloque.Hash);
        Writeln('PrevHash: ', Bloque.PreviousHash);
        Writeln;
    end;
end;

// MAIN PRINCIPAL
// var
//     Blockchain: TBlockchain;
//     DOTCode: string;
// begin
//     Blockchain := TBlockchain.Create;
//     try
//         // Insertar correos automáticamente al ejecutar
//         Blockchain.AgregarBloque(TCorreo.Create(1, 'Reunión'));
//         Blockchain.AgregarBloque(TCorreo.Create(2, 'Entrega de proyecto'));
//         Blockchain.AgregarBloque(TCorreo.Create(3, 'Aviso importante'));
//         Blockchain.AgregarBloque(TCorreo.Create(4, 'Recordatorio de pago'));
//         Blockchain.AgregarBloque(TCorreo.Create(5, 'Actualización de sistema'));

//         // Mostrar la blockchain completa
//         Blockchain.MostrarCadena;

//         // Generar DOT
//         DOTCode := Blockchain.GenerarDOT;
//         WriteLn(DOTCode);
//         ReadLn;
//     finally
//         Blockchain.Free;
//     end;
end.

{
FLUJO DEL ALGORITMO

1. Se crea la clase TBlockChain que contiene una lista de bloques (FChain).
2. Al crear la instancia de TBlockChain, se genera el bloque génesis (primer bloque) con datos predeterminados.
3. La función AgregarBloque permite añadir nuevos bloques a la cadena. Cada bloque contiene varios datos. Para iniciar, se crea el bloque con un hash inicial utilizando Nonce 0.
4. El método Minar implementa un algoritmo de prueba de trabajo, el objetivo es que el hash del Nuevo bloque empiece con 4 0's o con el número definido en dificultad.
    Por ello, el nonce va cambiando, para encontrar un número que al concaternalo con el resto del texto, se cumpla que el nuevo hash tenga 4 0's al inicio.
}