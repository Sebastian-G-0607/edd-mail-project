# Manual Técnico - EDDMail

## Índice
1. [Introducción](#introducción)
2. [Arquitectura del Sistema](#arquitectura-del-sistema)
3. [Estructuras de Datos Implementadas (DTA)](#estructuras-de-datos-implementadas-dta)
4. [Modelos de Datos](#modelos-de-datos)
5. [Componentes de la Interfaz Gráfica](#componentes-de-la-interfaz-gráfica)
6. [Configuración del Proyecto](#configuración-del-proyecto)
7. [Flujo de Datos](#flujo-de-datos)
8. [Métodos Principales](#métodos-principales)

---

## Introducción

EDDMail es un sistema de correo electrónico desarrollado en Pascal/Object Pascal utilizando Lazarus. El proyecto implementa múltiples estructuras de datos avanzadas para gestionar usuarios, correos electrónicos, contactos y diferentes funcionalidades del sistema de correo.

### Tecnologías Utilizadas
- **Lenguaje**: Object Pascal (Free Pascal)
- **IDE**: Lazarus
- **Visualización**: GraphViz (DOT) para generar reportes gráficos
- **Arquitectura**: Orientada a objetos con gestión manual de memoria

---

## Arquitectura del Sistema

### Estructura de Carpetas
```
src/
├── EDDMail.lpr          # Archivo principal del programa
├── Globals/             # Variables globales
├── DTA/                 # Estructuras de datos
├── Models/              # Modelos de datos
├── GUI/                 # Interfaz gráfica de usuario
├── utils/               # Utilidades
└── lib/                 # Librerías compiladas
```

### Componentes Principales
1. **Sistema de Usuarios**: Gestión de usuarios con listas enlazadas
2. **Sistema de Correos**: Manejo de emails con diferentes estructuras
3. **Sistema de Contactos**: Lista circular enlazada
4. **Sistema de Borradores**: Árbol AVL
5. **Sistema de Favoritos**: Árbol B
6. **Matriz Dispersa**: Para relaciones entre usuarios

---

## Estructuras de Datos Implementadas (DTA)

### 1. Lista Enlazada Simple (LinkedList.pas)

**Propósito**: Almacenar la lista de usuarios del sistema.

**Estructura del Nodo**:
```pascal
TNode = record
    user: PUser;
    next: PNode;
end;
```

**Métodos Principales**:
- `Create()`: Constructor que inicializa con usuario root
- `append(user: PUser): Boolean`: Añade un nuevo usuario verificando duplicados
- `includes(email: String): PUser`: Busca usuario por email
- `includesID(id: Integer): Boolean`: Verifica existencia por ID
- `checkPassword(pass: String): PUser`: Autentica usuario por contraseña
- `print()`: Imprime lista completa de usuarios
- `graph()`: Genera visualización DOT/SVG

**Características**:
- Verificación de emails únicos
- Auto-asignación de IDs
- Usuario root predefinido
- Generación automática de reportes gráficos

### 2. Árbol AVL (AVLTree.pas)

**Propósito**: Almacenar borradores de emails de cada usuario.

**Estructura del Nodo**:
```pascal
TNode = class
private
    Draft: TDraft;
    Left, Right: TNode;
    Height: Integer;
```

**Métodos Principales**:
- `Add(ADraft: TDraft)`: Inserción con auto-balanceo
- `Delete(AValue: Integer)`: Eliminación manteniendo balance
- `SRR(Node: TNode)`: Rotación simple derecha
- `SRL(Node: TNode)`: Rotación simple izquierda
- `DRR(Node: TNode)`: Rotación doble derecha
- `DRL(Node: TNode)`: Rotación doble izquierda
- `Preorder()`: Recorrido preorden
- `Inorder()`: Recorrido inorden
- `Postorder()`: Recorrido postorden
- `GenDot(username: String)`: Generación de gráfico

**Características**:
- Balance automático O(log n)
- Múltiples tipos de recorrido
- Búsqueda eficiente por ID
- Visualización gráfica automática

### 3. Árbol B (BTree.pas)

**Propósito**: Almacenar emails favoritos con acceso eficiente.

**Estructura del Nodo**:
```pascal
TBTreeNode = class
private
    FKeys: array of PEmail;
    FChildren: array of TBTreeNode;
    FLeaf: Boolean;
    FCount: Integer;
    FOrder: Integer;
```

**Métodos Principales**:
- `Insert(email: PEmail)`: Inserción con división de nodos
- `Remove(Key: Integer)`: Eliminación con fusión/redistribución
- `Search(Key: Integer): Boolean`: Búsqueda eficiente
- `SplitChild(i: Integer)`: División de nodos llenos
- `Merge(idx: Integer)`: Fusión de nodos
- `BorrowFromPrev/Next()`: Redistribución de claves
- `TraverseToArray()`: Conversión a array ordenado

**Características**:
- Orden configurable (por defecto 5)
- Operaciones balanceadas O(log n)
- Manejo automático de overflow/underflow
- Almacenamiento eficiente en memoria

### 4. Lista Doblemente Enlazada (DoublyLinkedList.pas)

**Propósito**: Bandeja de entrada de emails de cada usuario.

**Estructura del Nodo**:
```pascal
TNode = record
    email: PEmail;
    next: PNode;
    previous: PNode;
end;
```

**Métodos Principales**:
- `add(mail: PEmail)`: Inserción al final
- `remove(mail: PEmail)`: Eliminación con reconexión
- `sortAlphabetically()`: Ordenamiento burbuja por asunto
- `toList(): PEmailArray`: Conversión a array
- `graph(username: string)`: Visualización gráfica

**Características**:
- Navegación bidireccional
- Inserción/eliminación O(1) en extremos
- Ordenamiento por asunto de email
- Manejo de casos especiales (1 elemento, vacía)

### 5. Lista Circular Enlazada (CircularLinkedList.pas)

**Propósito**: Lista de contactos de cada usuario.

**Métodos Principales**:
- `add(user: PUser)`: Añade contacto al final
- `remove(user: PUser)`: Elimina contacto específico
- `includes(email: string): PUser`: Busca contacto por email
- `getFirst()`: Obtiene primer contacto
- `getNext(current: PUser)`: Navegación circular hacia adelante
- `getPrevious(current: PUser)`: Navegación circular hacia atrás

**Características**:
- Estructura circular (tail apunta a head)
- Navegación infinita en ambas direcciones
- Búsqueda por email
- Manejo especial para lista vacía y un elemento

### 6. Cola (Queue.pas)

**Propósito**: Emails programados para envío futuro.

**Métodos Principales**:
- `enqueue(mail: PEmail)`: Añade email al final
- `dequeue(): PEmail`: Extrae email del frente
- `isEmpty(): Boolean`: Verifica si está vacía
- `sort()`: Ordena por fecha de envío
- `toArray(): PEmailArray`: Conversión a array

**Características**:
- FIFO (First In, First Out)
- Ordenamiento por fecha
- Operaciones O(1) para enqueue/dequeue
- Manejo automático de punteros head/rear

### 7. Pila (Stack.pas)

**Propósito**: Papelera de emails eliminados.

**Métodos Principales**:
- `push(mail: PEmail)`: Añade email al tope
- `pop(): PEmail`: Extrae email del tope
- `empty()`: Vacía completamente la pila
- `toArray(): PEmailArray`: Conversión a array

**Características**:
- LIFO (Last In, First Out)
- Operaciones O(1)
- Función de vaciado completo
- Manejo de casos de 1 elemento y pila vacía

### 8. Matriz Dispersa (SparseMatrix.pas)

**Propósito**: Registro de relaciones de comunicación entre usuarios.

**Estructura de Nodos**:
```pascal
// Nodo interno (contiene datos)
TInternalNode = record
    row: string;          // Usuario emisor
    column: string;       // Usuario receptor
    detail: Integer;      // Cantidad de emails enviados
    right, left, up, down: Pointer;
end;

// Nodo cabecera (filas/columnas)
THeaderNode = record
    row: string;
    column: string;
    hIndex: Integer;
    next, previous: PHeaderNode;
    access: PInternalNode;
end;
```

**Métodos Principales**:
    - `insert(row, column: string)`: Inserta/incrementa relación
    - `checkOrCreateRow(row: string)`: Maneja cabeceras de fila
    - `checkOrCreateColumn(column: string)`: Maneja cabeceras de columna
    - `insertToMatrix()`: Lógica compleja de inserción con conexiones
    - `genDot()`: Visualización completa de la matriz

    **Características**:
    - Eficiencia espacial para datos dispersos
    - Conexiones ortogonales (horizontal y vertical)
    - Auto-creación de cabeceras
    - Incremento automático de contadores
    - Visualización completa de relaciones

### Árbol Merkle (MerkleTree.pas)

Breve contrato:
- Inputs: punteros a objetos `PEmail` (cada hoja representa un email).
- Output: raíz (hash) del árbol Merkle y representación DOT/SVG para reportes.
- Errores: si no hay hojas, la raíz es nula y la generación de DOT indica "Árbol vacío".

Principales responsabilidades:
- Calcular un hash compacto por cada email (función `GetHash`) usando SHA-1 sobre un JSON con remitente, asunto, fecha y cuerpo.
- Construir nodos hoja (`TMerkleNode.CreateLeaf`) y nodos internos (`TMerkleNode.CreateInternal`) que combinan hashes de hijos.
- Recalcular toda la raíz al insertar (`TMerkle.Insert` que llama a `BuildTree`) para garantizar que Root represente el estado actual.
- Generar una representación DOT mediante `GenerateDot` y escribir/convertir a SVG con `GenDot`.

Métodos clave y comportamiento:
- `GetHash(email: PEmail): String` — crea un JSON con campos relevantes y calcula SHA-1 hexadecimal.
- `TMerkleNode.CreateLeaf(APrivate: PEmail)` — construye hoja y calcula su hash.
- `TMerkleNode.CreateInternal(ALeft, ARight: TMerkleNode)` — crea nodo interno; si falta `Right` duplica `Left` para calcular hash (estrategia de paridad).
- `TMerkle.Insert(AEmail: PEmail)` — añade una hoja a la lista `Leaves` y reconstruye el árbol con `BuildTree`.
- `BuildTree` — construye iterativamente niveles superiores combinando pares de nodos hasta obtener la raíz.
- `GenerateDot` / `GenerateDotRecursive` — crea nodos y enlaces para GraphViz. `GenDot(username)` escribe archivo .dot, lo convierte a .svg y lo abre si se genera correctamente.

Edge cases y notas de diseño:
- Si `Leaves.Count = 0` la raíz queda `nil` y la DOT indica "Árbol vacío".
- Cuando hay número impar de nodos en un nivel, el nodo izquierdo se duplica para asegurar pares (esta decisión afecta el hash).
- Uso de SHA-1 (rápido y suficiente para integridad en este contexto educativo), pero para entornos críticos se recomienda SHA-256.

### Blockchain (Blockchain.pas)

Breve contrato:
- Inputs: punteros a `PEmail` para agregar contenido de bloque.
- Output: lista en memoria de bloques (`FChain`), función de export/visualización DOT/SVG.
- Errores: si falla creación de directorios o ejecución de `dot`, se muestra un diálogo de error o mensajes de consola.

Principales responsabilidades:
- Representar bloques `TBlock` con campos: `Index`, `Timestamp`, `Data: PEmail`, `PreviousHash`, `Nonce`, `Hash`.
- Calcular hash del bloque a partir de índice, timestamp, campos del email, nonce y previousHash (`CalcularHash`).
- Implementar prueba de trabajo (`Minar`) incrementando `Nonce` hasta obtener un hash con N ceros al inicio (dificultad configurable).
- Mantener la cadena en `TBlockChain.FChain` y ofrecer utilidades: `AgregarBloque`, `MostrarCadena`, `GenerarDOT`.

Métodos clave y comportamiento:
- `HashString(const Texto: string): string` — envuelve en JSON y calcula SHA-1 en hexadecimal para obtener una representación del hash.
- `TBlock.Create(AIndex, AData, APrevHash)` — inicializa bloque con `Nonce = 0` y calcula hash inicial.
- `TBlock.CalcularHash` — concatena índice, timestamp, campos del email, nonce y previousHash, y obtiene SHA-1.
- `TBlock.Minar(Dificultad: Integer)` — loop que incrementa `Nonce` y recalcula hash hasta que los primeros `Dificultad` caracteres sean '0'.
- `TBlockchain.Create` — crea la lista `FChain`, inicializa correo génesis y añade el bloque génesis.
- `TBlockchain.AgregarBloque(AData: PEmail)` — crea un nuevo bloque con `PreviousHash` del último bloque, lo mina con dificultad (ej. 4) y lo añade a la lista.
- `TBlockchain.GenerarDOT` — exporta cada bloque como un nodo con datos resumidos (hash corto, nonce, asunto, id) y enlaza bloques; ejecuta `dot` para generar SVG y abre el resultado con `xdg-open`.

Consideraciones y edge-cases:
- La función de hashing usa SHA-1; para pruebas didácticas está bien, pero no es resistente a ataques en producción.
- El método `Minar` puede consumir CPU dependiendo de la `Dificultad`; cuidado en UI/threads para no bloquear la interfaz.
- `GenerarDOT` intenta crear directorios con `ForceDirectories`; si falla, muestra diálogo de error.
- El destructor libera objetos en `FChain`, pero los `PEmail` asociados son manejados externamente: hay que asegurar gestión de memoria coherente al integrarlo en la aplicación.

### Grafo no dirigido (UndirectedGraph.pas)

Breve contrato:
- Inputs: punteros a `PUser` para crear nodos y conexiones por email/id.
- Output: lista ligada de nodos (`root`) y array dinámico `connections` que almacena aristas (tipo `edge`).

Principales responsabilidades:
- Mantener nodos usuarios como una lista enlazada simple (`TNodoGrafo`) donde cada nodo tiene un `PUser`.
- Registrar conexiones (aristas) en `connections` como pares `rootNode` -> `destinationNode`. Aunque se llama "UndirectedGraph", las conexiones se almacenan como pares y se evita duplicidad en `CheckDuplicateConnection`.
- Ofrecer búsquedas de nodo por email (`SearchNode`), recorrido y generación de reportes DOT (`GenDot`).

Métodos clave y comportamiento:
- `TNodoGrafo.Create(avalue: PUser)` — constructor básico que guarda la referencia a `PUser`.
- `Graph.Create` — inicializa `root`, `connectionCounter` y reserva espacio inicial para `connections`.
- `CreateNode(value: PUser)` — añade nodo al final de la lista enlazada si no existe (usa `SearchNode` por email para evitar duplicados).
- `CreateConnection(rootNode: string; destinationNode: string)` — busca nodos por email y crea una `edge` si ambos existen y la conexión no es duplicada.
- `CheckDuplicateConnection(rootNode, destinationNode: TNodoGrafo): boolean` — evita duplicar la misma arista en sentido inverso (garantiza que A-B y B-A no se repitan).
- `TraverseGraph` — imprime lista de nodos y lista de conexiones por consola (útil para debugging).
- `GenDot` — genera archivo DOT con nodos etiquetados por ID y email, ejecuta `dot` para un SVG y lo abre con `xdg-open`.

Edge cases y notas:
- `connections` tiene longitud inicial fija (100) y se incrementa únicamente con `SetLength` si se implementa; actualmente la implementación confía en ese espacio inicial: si hay >100 conexiones habría que ajustar la lógica para crecer dinámicamente.
- `CheckDuplicateConnection` compara punteros a nodos; asegura que no se añada la misma arista invertida. Sin embargo, no impide añadir exactamente la misma dirección (A->B) dos veces si la lógica cambia; la comprobación podría ampliarse para cubrir ambos sentidos explícitamente.
- La representación DOT usa `arrowhead=none` (visualmente no dirigido). Asegurar que los strings mostrados no contengan comillas nuevas o saltos no escapados.

---

## Modelos de Datos

### 1. Clase User (User.pas)

**Propósito**: Representa un usuario del sistema con todas sus funcionalidades.

**Atributos Principales**:
```pascal
private
    ID: Integer;
    Name, Email, Username, Password, Number: String;
    ContactList: Pointer;      // TCircularLinkedList
    EmailList: Pointer;        // TDoublyLinkedList  
    Trash: Pointer;            // TStack
    Outbox: Pointer;           // TQueue
    Drafts: TAVLTree;          // Árbol AVL
    Favorites: TBTree;         // Árbol B
```

**Métodos de Gestión de Contactos**:
- `addContact(user: PUser)`: Añade contacto con validaciones
- `deleteContact(user: PUser)`: Elimina contacto
- `getFirstContact()`: Obtiene primer contacto
- `getNextContact()`: Navegación circular
- `isContact(mail: String): Boolean`: Verifica si es contacto

**Métodos de Gestión de Emails**:
- `sendEmail(mail: PEmail; recipient: PUser)`: Envía a contacto
- `sendEmailToANonContact()`: Envía a no-contacto
- `addEmailToList()`: Añade a bandeja de entrada
- `deleteEmail()`: Mueve a papelera
- `sortEmails()`: Ordena por asunto

**Métodos de Papelera**:
- `getTrash()`: Obtiene emails eliminados
- `popTrash()`: Elimina último email de papelera
- `emptyTrash()`: Vacía papelera completa

**Métodos de Emails Programados**:
- `addToOutbox()`: Programa email para envío futuro
- `sendEmailsFromOutbox()`: Procesa emails programados
- `sortOutbox()`: Ordena por fecha

**Métodos de Borradores**:
- `addDraft()`: Guarda borrador
- `removeDraft()`: Elimina borrador
- `preorderDrafts()`: Recorrido preorden
- `inorderDrafts()`: Recorrido inorden
- `postorderDrafts()`: Recorrido postorden

**Métodos de Favoritos**:
- `addToFavorites()`: Marca email como favorito
- `removeFromFavorites()`: Quita de favoritos
- `searchInFavorites()`: Busca email favorito
- `getFavoritesList()`: Lista ordenada de favoritos

### 2. Clase Email (Email.pas)

**Propósito**: Representa un mensaje de correo electrónico.

**Atributos**:
```pascal
private
    ID: string;
    Sender, Recipient: string;
    State: Boolean;           // Leído/No leído
    Scheduled: Boolean;       // Programado/Inmediato
    Subject: String;
    Date: TDateTime;
    Body: String;
```

**Constructores**:
- `Create(Sender_, Recipient_, Subject_, Body_)`: Email inmediato
- `Create(..., Date_: TDateTime)`: Email programado

**Métodos Principales**:
- `toString()`: Representación completa del email
- `getIntegerID()`: Conversión de ID a entero
- `getState()`: Estado como texto ("Read"/"Unread")
- `getScheduled()`: Estado programado como texto

**Características**:
- ID auto-incrementado global
- Manejo de fechas automático
- Estados booleanos con representación textual

### 3. Clase Draft (Draft.pas)

**Propósito**: Representa un borrador de email.

**Atributos**:
```pascal
private
    ID: Integer;
    Sender, Recipient, Subject, Body: String;
```

**Métodos**:
- `toString()`: Representación formateada
- Getters y setters para todos los atributos

**Características**:
- ID auto-incrementado independiente
- Estructura simplificada (sin fechas ni estados)
- Ideal para almacenamiento en árbol AVL

---

## Componentes de la Interfaz Gráfica

### 1. Sistema de Login (login.pas)

**Funcionalidades**:
- Autenticación de usuarios
- Creación de nuevas cuentas
- Validación de credenciales
- Redirección según tipo de usuario (root/normal)

**Componentes**:
- `loginButton`: Autenticación
- `createAccountButton`: Registro nuevo usuario
- `userTextBox`: Campo de email/usuario
- `passwordTextBox`: Campo de contraseña

### Control de Login (loginControl)

Breve contrato:
- Inputs: email y contraseña desde los campos de la UI. Opcionalmente datos para crear cuenta (nombre, email, pass, etc.).
- Output: sesión de usuario (carga de estructuras personales y redirección a menú correspondiente) o mensajes de error.
- Errores: credenciales inválidas, usuario no existente, usuario ya registrado al crear cuenta.

Responsabilidades principales:
- Validar campos de entrada (formato de email, longitud de contraseña, campos obligatorios).
- Consultar la lista global de usuarios (`usersList`, `LinkedList`) para verificar existencia y obtener `PUser` si corresponde.
- Verificar contraseña usando la función de autenticación disponible en la lista enlazada (`checkPassword` o método equivalente) y, en caso de éxito, inicializar la sesión del usuario en memoria.
- Manejar la creación de cuentas: verificar duplicados (por email), construir objeto `User`, asignar ID, persistir en la estructura global y actualizar vistas/formularios.
- Gestionar flujos de error y UI: mostrar mensajes de validación, enfoque en el campo con error, y bloquear botones mientras se procesa.

Métodos/acciones típicas (conceptuales) observados en la integración del proyecto:
- `ValidateCredentials(email, pass): boolean` — validador de formato; delega comparación real de password a la lista de usuarios.
- `Authenticate(email, pass): PUser` — consulta `usersList` y retorna puntero al usuario si contraseña coincide, `nil` en caso contrario.
- `CreateAccount(userData): boolean` — valida datos, verifica duplicado con `includes(email)`, crea `PUser`, lo inserta y retorna éxito/fracaso.
- `InitUserSession(user: PUser)` — carga estructuras personales (inbox, favoritos, etc.) y abre el formulario de usuario adecuado.

Edge cases y notas de diseño:
- Debe evitarse bloqueo de la UI en operaciones potencialmente lentas (p. ej. carga masiva); usar hilos o procesos ligeros si es necesario.
- Sanitizar entradas para evitar problemas con caracteres especiales en nombres o emails usados luego en archivos DOT/paths.
- El control de login depende de la consistencia de `usersList`: si la lista se modifica desde otra rutina, sincronizar accesos o prevenir condiciones de carrera.

### 2. Menú Root (rootmenu.pas)

**Funcionalidades**:
- Carga masiva de usuarios
- Carga masiva de emails
- Reportes del sistema
- Gestión de comunidades

### 3. Menús de Usuario

**Categorías de Formularios**:
- **Contactos**: Añadir, eliminar, listar contactos
- **Emails**: Componer, leer, eliminar emails
- **Borradores**: Crear, editar, eliminar borradores
- **Favoritos**: Marcar, ver, quitar favoritos
- **Programados**: Programar envíos futuros
- **Papelera**: Ver, restaurar, vaciar
- **Perfil**: Actualizar información personal

---

## Configuración del Proyecto

### Archivo Principal (EDDMail.lpr)

```pascal
program EDDMail;
{$mode objfpc}{$H+}
uses
  Interfaces, Forms, datetimectrls, Login;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(TloginForm, loginForm);
  Application.Run;
end.
```

### Variables Globales (Globals.pas)

```pascal
var
    usersList: PLinkedList;        // Lista principal de usuarios
    currentUser: PUser;            // Usuario actualmente logueado
    relationsMatrix: PSparseMatrix; // Matriz de relaciones
    listaComunidades: PListaDeListas; // Sistema de comunidades
```

### Inicialización del Sistema

1. **Creación de estructuras globales**
2. **Usuario root predefinido**
3. **Inicialización de matriz dispersa**
4. **Sistema de comunidades**

---

## Flujo de Datos

### 1. Registro de Usuario
1. Validación de datos en GUI
2. Verificación de email único
3. Creación de objeto User
4. Inserción en LinkedList global
5. Inicialización de estructuras personales

### 2. Envío de Email
1. Verificación de contacto
2. Validación de contenido
3. Creación de objeto Email
4. Inserción en bandeja del destinatario
5. Actualización de matriz de relaciones

### 3. Gestión de Favoritos
1. Selección de email
2. Inserción en B-Tree de favoritos
3. Mantenimiento automático de balance
4. Búsqueda eficiente posterior

### 4. Generación de Reportes
1. Recorrido de estructuras de datos
2. Generación de archivos DOT
3. Conversión a SVG con GraphViz
4. Apertura automática de visualización

---

## Métodos Principales

### Algoritmos de Balanceo (AVL)

**Rotación Simple Derecha (SRR)**:
```pascal
function TAVLTree.SRR(Node: TNode): TNode;
var Temp: TNode;
begin
    Temp := Node.Left;
    Node.Left := Temp.Right;
    Temp.Right := Node;
    // Actualizar alturas
    Node.Height := Max(HeightOf(Node.Left), HeightOf(Node.Right)) + 1;
    Temp.Height := Max(HeightOf(Temp.Left), Node.Height) + 1;
    Result := Temp;
end;
```

### Algoritmos de Árbol B

**División de Nodos**:
```pascal
procedure TBTreeNode.SplitChild(i: Integer);
var y, z: TBTreeNode; mid: Integer;
begin
    y := FChildren[i];
    z := TBTreeNode.Create(FOrder, y.FLeaf);
    mid := (FOrder div 2) - 1;
    z.FCount := y.FCount - mid - 1;
    // Copiar claves al nuevo nodo
    for j := 0 to z.FCount - 1 do
        z.FKeys[j] := y.FKeys[j + mid + 1];
    // Mover clave media al padre
    FKeys[i] := y.FKeys[mid];
    FChildren[i + 1] := z;
    Inc(FCount);
end;
```

### Algoritmos de Matriz Dispersa

**Inserción Compleja**:
El algoritmo maneja múltiples casos:
1. Primera inserción en fila/columna
2. Inserción antes del nodo de acceso
3. Inserción después del nodo de acceso
4. Incremento de contador si ya existe

### Generación de Visualizaciones

Todas las estructuras implementan métodos `graph()` o `GenDot()` que:
1. Crean archivos DOT con sintaxis GraphViz
2. Ejecutan comandos del sistema para conversión
3. Abren automáticamente el resultado en navegador

---

## Conclusiones Técnicas

### Fortalezas del Sistema
1. **Eficiencia**: Uso óptimo de estructuras de datos especializadas
2. **Escalabilidad**: Operaciones balanceadas O(log n) en árboles
3. **Visualización**: Reportes gráficos automáticos
4. **Modularidad**: Separación clara de responsabilidades
5. **Robustez**: Manejo de casos especiales y validaciones

### Consideraciones de Rendimiento
- LinkedList: O(n) para búsquedas, O(1) para inserción
- AVL Tree: O(log n) para todas las operaciones
- B-Tree: O(log n) con factor de ramificación alto
- Matriz Dispersa: O(1) para inserción, eficiente en espacio

### Gestión de Memoria
- Uso de punteros y New/Dispose para control manual
- Liberación explícita en finalization
- Manejo cuidadoso de referencias circulares

Este manual técnico documenta la implementación completa del sistema EDDMail, proporcionando una referencia detallada para desarrolladores y mantenimiento futuro del código.