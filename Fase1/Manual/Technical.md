# Manual Técnico: EDDMail 📧🛠️

## 1. Arquitectura General 🏗️

La aplicación **EDDMail** está desarrollada en Pascal utilizando el framework Lazarus/Free Pascal para la interfaz gráfica (GUI). Su arquitectura está dividida en módulos que representan tanto la lógica de negocio como la interfaz de usuario y las estructuras de datos fundamentales.

## 2. Estructura de Carpetas 📁

- **src/**: Contiene todo el código fuente y recursos principales.
  - **EDDMail.lpr**: Archivo principal del programa, punto de entrada.
  - **GUI/**: Formularios y lógica de la interfaz gráfica (login, menús, usuario, root, etc.).
  - **Globals/**: Variables globales y estructuras compartidas.
  - **Models/**: Modelos de datos (usuario, email, etc.).
  - **DTA/**: Estructuras de datos (listas, pilas, colas, matrices dispersas).
  - **lib/**: Archivos compilados y recursos.

## 3. División de Módulos 🧩

### 3.1. Interfaz Gráfica (GUI) 🎨
- **GUI/login/login.pas**: Lógica del formulario de inicio de sesión. Permite autenticación y navegación entre menús.
- **GUI/root/rootmenu.pas** y **GUI/user/userMenu/**: Menús para usuarios root y estándar.

### 3.2. Lógica y Modelos 🧠
- **Globals/Globals.pas**: Define variables globales como la lista de usuarios (`usersList`), el usuario actual (`currentUser`) y la matriz de relaciones (`relationsMatrix`).
- **Models/user/User.pas**: Clase principal para usuarios. Gestiona contactos, correos, papelera y bandeja de salida usando estructuras de datos personalizadas.

### 3.3. Estructuras de Datos (DTA) 🗃️
- **DTA/linkedList/LinkedList.pas**: Lista simplemente enlazada para usuarios.
- **DTA/circularLinkedList/CircularLinkedList.pas**: Lista circular para contactos.
- **DTA/doublyLinkedList/DoublyLinkedList.pas**: Lista doblemente enlazada para correos.
- **DTA/queue/Queue.pas**: Cola para correos programados.
- **DTA/stack/Stack.pas**: Pila para papelera de correos.
- **DTA/sparseMatrix/SparseMatrix.pas**: Matriz dispersa para relaciones entre usuarios.

## 4. Archivos Principales y Porciones Esenciales 📜

### 4.1. EDDMail.lpr
Archivo principal que inicializa la aplicación y lanza el formulario de login:
```pascal
begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TloginForm, loginForm);
  Application.Run;
end.
```

### 4.2. Globals.pas
Define variables globales y su inicialización:
```pascal
var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;
```

### 4.3. User.pas
Clase `TUser` con métodos para gestionar contactos, correos, papelera y bandeja de salida:
- **Contactos**: Lista circular 🔄
- **Correos**: Lista doblemente enlazada 🔗
- **Papelera**: Pila 🗑️
- **Bandeja de salida**: Cola 📤
- Métodos para enviar correos, agregar contactos, generar reportes y ordenar correos.

### 4.4. Estructuras de Datos
- **LinkedList.pas**: Implementa la lista de usuarios y métodos de búsqueda/autenticación.
- **CircularLinkedList.pas**: Permite gestión eficiente de contactos.
- **DoublyLinkedList.pas**: Almacena correos recibidos y permite ordenarlos/recorrerlos.
- **Queue.pas**: Gestiona correos programados para envío futuro.
- **Stack.pas**: Almacena correos eliminados (papelera).
- **SparseMatrix.pas**: Representa relaciones entre usuarios en una matriz dispersa.

## 5. Flujo de la Aplicación 🔄
1. **Inicio**: El programa inicia en `EDDMail.lpr` y muestra el formulario de login.
2. **Login**: El usuario se autentica usando la lista de usuarios.
3. **Menú**: Según el tipo de usuario (root o estándar), se muestra el menú correspondiente.
4. **Gestión de correos/contactos**: El usuario puede enviar correos, agregar contactos, programar envíos, eliminar correos y generar reportes visuales.

## 6. Reportes y Visualización 📊
Las estructuras de datos implementan métodos para generar archivos `.dot` y `.svg` que permiten visualizar gráficamente listas, pilas, colas y la matriz dispersa.

## 7. Resumen 📝
La aplicación está diseñada con una arquitectura modular, separando la lógica de negocio, la interfaz gráfica y las estructuras de datos. Esto facilita la mantenibilidad y escalabilidad del sistema.

---

## 8. Ejemplos y Explicaciones de Código 💡

A continuación se muestran fragmentos clave del código y su explicación:

### 8.1. Uso de Punteros en Estructuras 🧵
Las estructuras de datos y modelos usan punteros para gestionar memoria y referencias entre objetos. Por ejemplo, en la definición de usuario:
```pascal
PUser = ^TUser;
TUser = class
  ...
  ContactList: Pointer; // TCircularLinkedList(ContactList)
  EmailList: Pointer;   // TDoublyLinkedList(EmailList)
  Trash: Pointer;       // TStack(Trash)
  Outbox: Pointer;      // TQueue(Outbox)
  ...
end;
```
Esto permite que cada usuario tenga sus propias listas de contactos, correos, papelera y bandeja de salida, usando las estructuras personalizadas.

### 8.2. Métodos Principales de las Estructuras de Datos 🛠️

#### LinkedList (Usuarios) 👥
```pascal
function TLinkedList.includes(email: String): PUser;
```
Busca un usuario por email y retorna el puntero al usuario si existe.

#### CircularLinkedList (Contactos) 🔄
```pascal
procedure TCircularLinkedList.add(user: PUser);
function TCircularLinkedList.includes(email: string): PUser;
```
Permite agregar contactos y buscar si un email está en la lista.

#### DoublyLinkedList (Correos) 🔗
```pascal
procedure TDoublyLinkedList.add(mail: PEmail);
procedure TDoublyLinkedList.remove(mail: PEmail);
function TDoublyLinkedList.toList: PEmailArray;
```
Agrega, elimina y convierte la lista de correos a un arreglo para fácil acceso.

#### Queue (Bandeja de salida) 📤
```pascal
procedure TQueue.enqueue(mail: PEmail);
function TQueue.dequeue: PEmail;
function TQueue.isEmpty: Boolean;
```
Permite programar correos para envío futuro y procesarlos en orden FIFO.

#### Stack (Papelera) 🗑️
```pascal
procedure TStack.push(mail: PEmail);
function TStack.pop: PEmail;
procedure TStack.empty;
```
Gestiona los correos eliminados en orden LIFO y permite vaciar la papelera.

#### SparseMatrix (Relaciones) 🧩
```pascal
procedure TSparseMatrix.insert(row, column: String);
procedure TSparseMatrix.genDot();
```
Permite insertar relaciones entre usuarios y generar visualizaciones gráficas.

### 8.3. Ejemplo de Autenticación y Navegación 🔐
En el login, se usan los métodos de la lista de usuarios para autenticar:
```pascal
emailUser := usersList^.includes(enteredEmail);
if emailUser <> nil then
begin
  comparedUser := usersList^.checkPassword(password);
  if comparedUser = emailUser then
    ...
end;
```
Esto muestra cómo se usan punteros y métodos de las estructuras para validar usuarios.

### 8.4. Generación de Reportes 📈
Las estructuras implementan métodos para graficar su estado:
```pascal
procedure TCircularLinkedList.graph(username: String);
procedure TDoublyLinkedList.graph(username: String);
procedure TStack.graph(username: String);
procedure TQueue.graph(username: String);
```
Estos métodos generan archivos `.dot` y `.svg` para visualizar los datos.

---
✨ Estos fragmentos muestran cómo la aplicación aprovecha el uso de punteros y estructuras personalizadas para gestionar usuarios, correos y relaciones, manteniendo el código modular y eficiente.
