unit LZW;

{$mode objfpc}{$H+}

interface

uses
    SysUtils, Classes;

type
    TLZWCompressor = class
    private
        function FindInDictionary(const Dict: array of string;                  // función que devuelve el índice de la posición de un string dentro de un diccionario
                                    const Key: string; Count: integer): integer;
    public
        function Compress(const Input: ansistring): TBytes;                     // función para comprimir
        function Decompress(const Compressed: TBytes): ansistring;              // función para descomprimir
        procedure SaveToFile(AMessage: ansistring; AFileName: string);     // guarda los bytes comprimidos en un archivo
    end;

implementation

function TLZWCompressor.FindInDictionary(const Dict: array of string;
                                            const Key: string; Count: integer): integer;
var
    i: integer;
begin
    for i := 0 to Count - 1 do
    begin
        if Dict[i] = Key then       // comprueba si el String en en la posición i del diccionario es igual al string Key que estamos buscando
        begin
            Exit(i);
        end;
    end;
    Exit(-1);
end;

function TLZWCompressor.Compress(const Input: ansistring): TBytes;
var
    Dict: array of string;                      // contiene los strings, letras y palabras que se van formando durante el algoritmo
    Codes: array of word;                       // word es entero sin signo de 16 bits, contiene el código (número entero) de una letra o cadena formada
    DictSize, CodeCount, i, Index: integer;
    Current, Next: string;
begin
    SetLength(Dict, 4096);                      // se establece el tamaño del diccionario, 4096 posiciones
    for i := 0 to 255 do
        Dict[i] := Chr(i);                      // se llenan las primeras 256 posiciones del diccionario con los caracteres ASCII
    
    DictSize := 256;                            // tamaño actual del diccionario (índice donde se va a guardar el nuevo arreglo de caracteres)

    SetLength(Codes, 0);                        // el array de códigos empieza vacío
    CodeCount := 0;                             // 0 códigos
    Current := '';                              // w

    for i := 1 to Length(Input) do              // iterar sobre cada caracter de la entrada
    begin
        Next := Current + Input[i];             // wK, --> siendo K = Input[i]

        Index := FindInDictionary(Dict, Next, DictSize);        // wk existe ?

        if Index <> -1 then                     // si el string ya existe en el diccionario
        begin
            Current := Next;                    // w = wK
        end
        else
        begin
            Index := FindInDictionary(Dict, Current, DictSize);     // busca el código de w
            SetLength(Codes, CodeCount + 1);                        // aumenta el tamaño del array de códigos
            Codes[CodeCount] := Index;                              // guarda w en el array de códigos
            Inc(CodeCount);                                         // incrementa el contador

            if DictSize < Length(Dict) then                         // se verifica que no se haya sobrepasado el tamaño del diccionario
            begin
                Dict[DictSize] := Next;                             // se guarda wK en el diccionario
                Inc(DictSize);                                      // se incrementa el valor del índice del diccionario
            end;

            Current := Input[i];                                    // w = K
        end;
    end;

    if Current <> '' then                                       // si queda algo en w al final del bucle
    begin
        Index := FindInDictionary(Dict, Current, DictSize);     // busca el código de w
        SetLength(Codes, CodeCount + 1);
        Codes[CodeCount] := Index;                              // se guarda el código nuevo
        Inc(CodeCount);                                         // incrementa el contador de códigos
    end;

    // Convert to bytes
    SetLength(Result, CodeCount * 2);                       // Reserva espacio en el array 'Result' para almacenar todos los códigos, cada uno ocupa 2 bytes porque un word es de 16 bits. 
    for i := 0 to CodeCount - 1 do
    begin
        Result[i * 2] := Codes[i] and $FF;                  // Almacena el byte menos significativo del código en la posición correspondiente de 'Result'. and $FF el operador para extraer el byte menos significativo
        Result[i * 2 + 1] := (Codes[i] shr 8) and $FF;      // Almacena el byte más significativo del código en la siguiente posición de 'Result'. (Codes[i] shr 8) and $FF extrae el byte más significativo
    end;
end;

function TLZWCompressor.Decompress(const Compressed: TBytes): ansistring;       // revierte, convierte bytes a string
var
    Dict: array of string;
    Codes: array of word;
    DictSize, CodeCount, i: integer;
    PrevCode, CurrCode: word;
    PrevStr, CurrStr, Entry: string;
begin
    // Convert bytes to word codes
    CodeCount := Length(Compressed) div 2;          // cada código ocupa dos bytes, por lo que Compressed utiliza 2 posiciones por código, por eso dividido 2
    SetLength(Codes, CodeCount);
    for i := 0 to CodeCount - 1 do
        Codes[i] := Compressed[i * 2] + (Compressed[i * 2 + 1] shl 8);      // obtiene el código a partir de la unión del bit más significativo con el menos. shl es para obtener la parte alta

    SetLength(Dict, 4096);
    for i := 0 to 255 do
        Dict[i] := Chr(i);          // nuevamente se llena el diccionario con los 256 caracteres ASCII
    DictSize := 256;

    PrevCode := Codes[0];           // prevcode empieza siendo el primer código - código ASCII del primer caracter de la cadena
    PrevStr := Dict[PrevCode];      // str que representa al código PrevCode
    Result := PrevStr;              // el string empieza con el primer caracter

    for i := 1 to CodeCount - 1 do
    begin
        CurrCode := Codes[i];                   // obtener el código en la posición i

        if CurrCode < DictSize then             // si el diccionario contiene el código para esa cadena de caracteres
            CurrStr := Dict[CurrCode]           // el CurrStr corresponde a esa cadena de caracteres
        else if CurrCode = DictSize then        // si el código es igual al tamaño del diccionario
            CurrStr := PrevStr + PrevStr[1]     // entonces es el caso especial donde wK = w + w[0], se reconstruye la cadena con la cadena previa y su primer caracter
        else
            raise Exception.Create('Invalid code during decompression.');       // si es mayor, es un error

        Result := Result + CurrStr;         // el resultado acumulado se concatena con el string actual
        Entry := PrevStr + CurrStr[1];      // nueva entrada para el diccionario es w + w[0]

        if DictSize < Length(Dict) then
        begin
            Dict[DictSize] := Entry;        // se va reconstruyendo el diccionario
            Inc(DictSize);
        end;

        PrevStr := CurrStr;                 // actualizar PrevStr como el string actual
    end;
end;

procedure TLZWCompressor.SaveToFile(AMessage: ansistring; AFileName: String);
var
    Compressed: TBytes;
    FS: TFileStream;
begin
    Compressed := Compress(AMessage);
    ForceDirectories(ExtractFilePath(AFileName));
    FS := TFileStream.Create(AFileName, fmCreate);
    try
        if Length(Compressed) > 0 then
        FS.WriteBuffer(Compressed[0], Length(Compressed));
    finally
        FS.Free;
    end;
end;

// var
//     Compressor: TLZWCompressor;
//     OriginalText, DecompressedText: ansistring;
//     CompressedData: TBytes;
//     i: integer;

// begin
//     OriginalText := 'ABABABAABABABABABABABABABABABABABABABABA';

//     Compressor := TLZWCompressor.Create;
//     try
//         WriteLn('Original text:     ', OriginalText);
//         WriteLn('Original size:     ', Length(OriginalText), ' bytes');
//         WriteLn;

//         CompressedData := Compressor.Compress(OriginalText);
//         WriteLn('Compressed size:   ', Length(CompressedData), ' bytes');
//         Write('Compressed bytes:  ');
//         for i := 0 to Length(CompressedData) - 1 do
//             Write(CompressedData[i], ' ');
//         WriteLn;
//         WriteLn;

//         DecompressedText := Compressor.Decompress(CompressedData);
//         WriteLn('Decompressed text: ', DecompressedText);
//         WriteLn('Match:             ', BoolToStr(OriginalText =
//         DecompressedText, True));

//     finally
//         Compressor.Free;
//     end;

end.
