# Manual de Integración por Grupos — EDDMail Fase 1
**Grupo 11**  
**Curso:** Estructuras de Datos (EDD)   
**Funcionalidad:** Comunidades (Lista de listas: Comunidades → Usuarios)

---

## 1) Membrete integrantes — porcentaje de trabajo (0–100%)

| Nombre completo                           | Carné     | Rol principal                                                             | % |
|---|---|---|---:|
| **Christian David Chinchilla Santos**     | 202308227 | Estructura de **comunidades** (Find/Exists/Append, validaciones, punteros) | 30 |
| **Sebastián Antonio Romero Tzitizmit**    | 202201690 | **Usuarios en comunidad** (verificación e inserción en lista interna)       | 30 |
| **Eduardo Sebastián Gutiérrez Felipe**    | 202300694 | **Graphviz** (reporte visual de comunidades) + **GUI** de comunidades       | 40 |

**Total:** 100%

---

## 2) Estructura general (Lista de listas)

La integración se modela como una **lista simple de comunidades**, donde cada nodo de comunidad contiene un puntero a una **lista simple de usuarios**.


---
### Archivos/rutas del proyecto (Grupo 11)
- **Estructura (lista de listas):** `Fase1/src/lista-de-listas/ListaDeListas.pas`
- **Programa de prueba (consola):** `Fase1/src/lista-de-listas/test.pas`
- **GUI (formulario):** `Fase1/src/GUI/comunidadesmenu.pas` y `comunidadesmenu.lfm`
- **Proyecto Lazarus:** `Fase1/src/Integracion.lpi` (y archivos asociados)


## 3) ¿Cómo se integró en cada proyecto individual?

> **Requisito de entregable:** incluir capturas de cómo cada miembro integró su parte y capturas de estructuras/reportes. :contentReference[oaicite:5]{index=5}

### 3.1 Aporte de Christian (202308227) — **Comunidades**
**Archivo:** `Fase1/src/lista-de-listas/ListaDeListas.pas`  
**Puntos clave implementados:**
- **Buscar comunidad** (recorrido):  

  ```pascal
  function TListaDeListas.Find(const AComunidad: String): PComunidadNode;
  var p: PComunidadNode;
  begin
    Result := nil; p := cabeza;
    while p <> nil do begin
      if AnsiCompareText(p^.comunidad, AComunidad) = 0 then Exit(p);
      p := p^.siguiente;
    end;
  end;
  ```
- **Buscar comunidad**
    ```pascal
    function TListaDeListas.Exists(const AComunidad: String): Boolean;
    begin
    Result := Find(AComunidad) <> nil;
    end;
    ```
- **Insertar al final con validaciones y lista interna de usuarios**
```pascal
    function TListaDeListas.Append(const AComunidad: String): Boolean;
    var n: PComunidadNode;
    begin
        if Trim(AComunidad) = '' then Exit(False);
        if Exists(AComunidad) then Exit(False);
        New(n); n^.comunidad := AComunidad; n^.siguiente := nil;
        New(n^.usuarios); n^.usuarios^ := TListaDeUsuarios.Create;
        if cabeza = nil then begin cabeza := n; cola := n; end
        else begin cola^.siguiente := n; cola := n; end;
        Result := True;
    end;

```


### 3.2 Aporte de Sebastián (202201690) — Usuarios en comunidad
**Archivo:** `Fase1/src/lista-de-listas/ListaDeListas.pas`  

- **Verificar si un usuario ya pertenece a la comunidad:**
    ```pascal
    function TListaDeListas.UsuarioExisteEnComunidad(
    const nombreComunidad, nombreUsuario: string): Boolean;
    var comunidadActual: PComunidadNode; usuarioActual: PUsuarioNode;
    begin
    comunidadActual := Find(nombreComunidad); if comunidadActual = nil then Exit(False);
    usuarioActual := comunidadActual^.usuarios^.cabeza;
    while usuarioActual <> nil do begin
        if usuarioActual^.usuario = nombreUsuario then Exit(True);
        usuarioActual := usuarioActual^.siguiente;
    end;
    Result := False;
    end;
    ```


- **Agregar usuario al final de la lista interna**
    ```pascal
        function TListaDeListas.AgregarUsuarioAComunidad(
        const nombreComunidad, nombreUsuario: string): Boolean;
        var comunidadActual: PComunidadNode; nuevoUsuario: PUsuarioNode;
        begin
        comunidadActual := Find(nombreComunidad); if comunidadActual = nil then Exit(False);
        if UsuarioExisteEnComunidad(nombreComunidad, nombreUsuario) then Exit(False);
        New(nuevoUsuario); nuevoUsuario^.usuario := nombreUsuario; nuevoUsuario^.siguiente := nil;
        if comunidadActual^.usuarios^.cabeza = nil then begin
            comunidadActual^.usuarios^.cabeza := nuevoUsuario;
            comunidadActual^.usuarios^.cola := nuevoUsuario;
        end else begin
            comunidadActual^.usuarios^.cola^.siguiente := nuevoUsuario;
            comunidadActual^.usuarios^.cola := nuevoUsuario;
        end;
        Result := True;
        end;

    ```

### 3.3 Aporte de Eduardo Sebastián Gutiérrez Felipe (202300694) — Graphviz + GUI

**Archivos principales:**
- `Fase1/src/lista-de-listas/ListaDeListas.pas` → método `graph()`
- `Fase1/src/GUI/comunidadesmenu.pas` y `comunidadesmenu.lfm` → formulario de interfaz gráfica

**Responsabilidades:**
- Implementó el método **`graph()`**, encargado de generar un archivo `.dot` con la representación de la lista de listas y convertirlo en un `.svg` usando **Graphviz**.  
  - Muestra las **comunidades** como nodos principales.  
  - Cada comunidad enlaza con su lista de **usuarios** en nodos secundarios.  
  - Si una comunidad no tiene usuarios, se crea un nodo gris indicando *“Sin usuarios”*.  
- Integró la **interfaz gráfica (GUI)** en Lazarus/GTK para la gestión de comunidades:  
  - **Crear comunidad:** botón `Crear` llama a `listaComunidades^.Append(nombre)`.  
  - **Agregar usuario:** botón `Añadir` llama a `listaComunidades^.AgregarUsuarioAComunidad(comunidad, correo)`.  
  - **Generar reporte:** botón `Reporte de comunidades` invoca el método `graph()` y abre el archivo `.svg`.

**Fragmento de código relevante (Graphviz):**
```pascal
procedure TListaDeListas.graph();
begin
  filePath := './lista_listas_comunidades.dot';
  svgFilePath := './lista_listas_comunidades.svg';  
end;
```


## 4) Flujo de uso (GUI de Comunidades)

> Requisitos previos: proyecto compilado con Lazarus/GTK y Graphviz instalado (`dot` disponible en PATH).

**Pantalla:** `Fase1/src/GUI/comunidadesmenu.pas` / `comunidadesmenu.lfm`

1. **Crear comunidad (root)**
   - Campo **Nombre** → escribir el nombre de la comunidad.
   - Clic en **Crear**.
   - Internamente ejecuta: `listaComunidades^.Append(nombre)`.
   - Validaciones:
     - No permite nombre vacío.
     - Muestra error si la comunidad ya existe.

2. **Agregar usuario a comunidad**
   - Campo **Comunidad** → nombre exacto de una comunidad existente.
   - Campo **Correo** → identificador del usuario (correo/usuario).
   - Clic en **Añadir**.
   - Internamente ejecuta: `listaComunidades^.AgregarUsuarioAComunidad(comunidad, correo)`.
   - Validaciones:
     - Error si la comunidad **no existe**.
     - Error si el **usuario ya pertenece** a esa comunidad.
     - Inserción al **final de la lista** de usuarios de la comunidad.

3. **Generar reporte (Graphviz)**
   - Clic en **Reporte de comunidades**.
   - Internamente ejecuta: `listaComunidades^.graph()`.
   - Se generan los archivos:
     - `./lista_listas_comunidades.dot`
     - `./lista_listas_comunidades.svg`
   - El `.svg` se abre automáticamente (usa `xdg-open`).
---


## 5) Capturas 

### Interfaz realizada para comunidad
<img width="700" height="400" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484914543-2bec76c9-5729-44d6-9373-734d777ef2bb.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174744Z&X-Amz-Expires=300&X-Amz-Signature=ed50e9a933abf790f70b35a6ba312138db233fc3aba377ec636ed673f64b5759&X-Amz-SignedHeaders=host" />

### Definición de nodos y clases principales
<img width="670" height="673" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484917645-464d6dad-c98d-4cd4-bf99-cb409b7eb496.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174729Z&X-Amz-Expires=300&X-Amz-Signature=0ba6008a775b5efa7517395e73936efa36747cb437e7536442020b922b211f5c&X-Amz-SignedHeaders=host" />

### Constructor de la lista de usuarios y  constructor de la lista de comunidades
<img width="328" height="273" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484917932-48927562-6ef6-4fcc-9ee4-dab11d762cf4.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174716Z&X-Amz-Expires=300&X-Amz-Signature=ca3cffa356f3723b6ab137197ee93dc0367a9557acf7922eed9d3625ed80f8f8&X-Amz-SignedHeaders=host" />

### Funciones como: buscar, verificar y agregar

<img width="683" height="385" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484918458-aec973e6-0df6-4d70-a2a5-351962ff22a4.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174702Z&X-Amz-Expires=300&X-Amz-Signature=0e9ad3a07183502fb353df6d1112ed5c878dcaf8efb4ff47b8d05a3b5fee0fd9&X-Amz-SignedHeaders=host" />

<img width="690" height="695" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484918491-e79243b1-2a0e-4fb4-8d54-886dfc64f56b.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174648Z&X-Amz-Expires=300&X-Amz-Signature=01e323eade80f6312a89a0d616c094de9c20466df0b8010092ac6285ed18e282&X-Amz-SignedHeaders=host" />


### Funcion para revisar que el usuario exista en la comunidad y agregar usuario a la comunidad
<img width="801" height="330" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484918816-7ff6d083-f3de-4737-9932-fb39fbc2658f.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174636Z&X-Amz-Expires=300&X-Amz-Signature=d58518aa965425f6b68aa2472afe343ce9ac4ea690fa730bf6c570be6dded757&X-Amz-SignedHeaders=host" />

<img width="773" height="630" alt="imagen" src="https://github-production-user-asset-6210df.s3.amazonaws.com/140094248/484919084-ad9a7387-fb78-4410-be7b-4e944e521056.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T174030Z&X-Amz-Expires=300&X-Amz-Signature=77d3905ab34cdecf43ee1219bd6172b34499770d81e7cfd95a64cadcc7a4fbd7&X-Amz-SignedHeaders=host" />


### Función pare generar el reporte dot y svg

<img width="660" height="478" alt="Reporte" src="https://github-production-user-asset-6210df.s3.amazonaws.com/151082140/485256897-4072cd3a-708f-4ccd-a757-7d683f80720d.png?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAVCODYLSA53PQK4ZA%2F20250903%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20250903T175341Z&X-Amz-Expires=300&X-Amz-Signature=3a0b4dd56f2ea3104841b5c58b14435138186afa55e84f29619e0216f003e855&X-Amz-SignedHeaders=host" />

## 6) Eduardo Sebastian Gutierrez Felipe - Integración Individual

Dado que la integración se compone principalmente de dos archvivos (listadelistas.pas y comunidadesmenu.pas), la integración de estos al proyecto se realizó de la siguiente manera:

Ambos ficheros son código fuente de la aplicación, por lo que van en el directorio `src/`. En este proyecto, las responsabilidades de la aplicación están separadas en diferentes carpetas dentro de `src/` para mantener el código organizado. Siguiendo esta convención, se creó una carpeta llamada `listOflists` dentro del directorio `DTA/` para contener el archivo `listadelistas.pas`, que implementa la estructura de datos de lista de listas. Este archivo contiene las definiciones de las clases y métodos necesarios para manejar comunidades y usuarios. Luego, dentro de la carpeta `GUI/root/` se creo un direcotorio `comunidades` para guardar los archivos .lfm y .pas de la interfaz gráfica.

Para crear una instancia global de la lista de listas, se utilizó la siguiente porción de código en el fichero `src/Globals/Globals.pas`:

```pascal
var
    usersList: PLinkedList;
    currentUser: PUser;
    relationsMatrix: PSparseMatrix;
    listaComunidades: PListaDeListas; // Nuevo puntero global de lista de listas

implementation

initialization
    New(usersList);
    usersList^ := TLinkedList.Create;
    New(currentUser);
    New(relationsMatrix);
    relationsMatrix^ := TSparseMatrix.Create;
    New(listaComunidades); // Reserva espacio en el heap para el puntero
    listaComunidades^ := TListaDeListas.Create; // Crea la instancia de la lista de listas

finalization
    usersList^.Free;
    Dispose(usersList);
    Dispose(currentUser);
    relationsMatrix^.Free;
    Dispose(relationsMatrix);
    listaComunidades^.Free; // Libera memoria de la instancia
    Dispose(listaComunidades); // Libera memoria del puntero
end.

```

En los ficheros `src/GUI/root/rootmenu.pas` y `src/GUI/root/rootmenu.lfm` fue incluído un nuevo botón, llamado 'Manage communities', que al presionarlo, muestra la nueva interfaz para manejar las comunidades. La función que se encarga de esto, en el fichero `rootmenu.pas`, es la siguiente:

```pascal
procedure TrootForm.communitiesButtonClick(Sender: TObject);
begin
  if not Assigned(comunidadesForm) then
    comunidadesForm := TcomunidadesForm.Create(Self);
  comunidadesForm.Show;
  Self.Hide;
end;
```
Además, en `comunidadesmenu.pas` se remplazó una instancia local de la lista de listas, por la instancia global:

```pascal
uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Globals; // Importa la unidad de Globals

...........

procedure TcomunidadesForm.reporteButtonClick(Sender: TObject);
begin
  listaComunidades^.graph(); // Utiliza la instancia global de la lista de listas
end;

```

Modificación en la interfaz:

<img width="1093" height="601" alt="Screenshot From 2025-09-03 12-23-48" src="https://github.com/user-attachments/assets/65c360fe-d53c-4ced-96d2-9a892a188604" />

## Conclusiones

De esta manera, se logró correctamente la implementación del módulo de comunidades, integrándolo con la estructura de datos y la interfaz gráfica del proyecto principal.
