# Manual de Usuario 📖

Bienvenido a **EDDMail**. Este manual te guiará paso a paso en el uso de la aplicación, desde el inicio de sesión hasta la gestión de correos y contactos. Cada sección incluye espacio para imágenes ilustrativas.

---

Puedes iniciar la aplicación clonando el repositorio desde GitHub con https o SSH:

```bash
git clone https://github.com/Sebastian-G-0607/EDD2S2025_202300694.git
```
```bash
git clone git@github.com:Sebastian-G-0607/EDD2S2025_202300694.git
```
Navega al directorio de trabajo:

```bash
cd EDD2S2025_202300694/Fase2/src
```
Compila y ejecuta el proyecto (debes tener instalado Lazarus):

```bash
lazbuild EDDMail.lpr
./EDDMail
```

## 1. Login
Al iniciar la aplicación, se presenta la pantalla de inicio de sesión. Puedes iniciar sesión con usuario root o crear una nueva cuenta.
Las credenciales del usuario root son: root@edd.com y root123.

![Imagen 1](./img/1.png)

## 2. Login root
Inicia sesión con el usuario root para acceder al menú de administración.

![Imagen 2](./img/2.png)

## 3. Menú de root
Al iniciar sesión con el usuario root, verás un menú con las siguientes opciones. Presiona el botón "Load Users" para seleccionar un archivo json con la lista de usuarios, y el botón "Load Emails" para seleccionar un archivo json con los correos que cada usuario enviará.

![Imagen 3](./img/3.png)

## 4. File chooser
Puedes navegar por tu sistema de archivos para seleccionar el archivo deseado.

![Imagen 4](./img/4.png)

## 5. Reporte de usuarios
Si presionas Users Report, se generará una gráfica con la lista de usuarios. Este se abrirá en tu navegador predeterminado.

![Imagen 5](./img/5.png)

## 6. Inicia sesión con un usuario normal
Al iniciar sesión con un usuario del sistema, verás el siguiente menú principal:

![Imagen 6](./img/6.png)

## 7. Bandeja de entrada
Al presionar la opción Inbox verás la bandeja de entrada, donde puedes gestionar tus correos, ver la cantidad de correos no leídos y además, ordenar tus emails por orden alfabético según el asunto. Para ver el detalle de un email, simplemente haz clic sobre él.

![Imagen 7](./img/7.png)

## 8. Enviar correo
Al presionar la opción "Send email", se abrirá una ventana para redactar y enviar un nuevo correo (debes tener agregado al destinatario en tu lista de contactos).

![Imagen 8](./img/8.png)

## 9. Papelera de reciclaje
La opción "Trash" te permite ver y gestionar tus correos eliminados. Aquí puedes buscar correos por palabras clave en el asunto. También puedes eliminar permanentemente el primer correo de la lista con la opción "Delete", o vaciar la papelera completamente con la opción "Empty Trash".

![Imagen 9](./img/9.png)

## 10. Programar un correo
Al presionar la opción "Schedule email", se abrirá una ventana para programar el envío de un correo en una fecha y hora específicas. La fecha debe ser una fecha futura y el destinatario debe estar en tu lista de contactos.

![Imagen 10](./img/10.png)

## 11. Correos programados
Visualización y gestión de correos programados. Con el botón "Send All", puedes enviar todos los correos programados automáticamente.

![Imagen 11](./img/11.png)

## 12. Añadir contacto
En esta ventana puedes agregar un nuevo contacto a tu lista. Debes ingresar el correo electrónico del contacto. Si no existe, se mostrará un mensaje de error.

![Imagen 12](./img/12.png)

## 13. Ver contactos
Al seleccionar "My Contacts", puedes ver la lista de contactos agregados.

![Imagen 13](./img/13.png)

## 14. Actualizar perfil
Modificar datos personales.

![Imagen 14](./img/14.png)

## 15. Ejemplo de envío de correos
En este ejemplo, el usuario con el correo lgarcia@edd.com envía una serie de correos al usuario con correo mitzep@edd.com.

![Imagen 15](./img/15.png)

## 16. Visualización de los correos recibidos
Al iniciar sesión con el usuario mitzep@edd.com, podrás ver todos los correos que ha recibido.

![Imagen 16](./img/16.png)

## 17. Ver un correo específico
Al hacer clic en un correo de la bandeja de entrada, podrás ver su contenido completo. Al hacerlo, el correo se marcará como leído. También puedes presionar el botón "Delete" para enviar el correo a la papelera.

![Imagen 17](./img/17.png)


## 18. Ordenar alfabéticamente
Al hacer clic en el botón "A-Z", los correos de la bandeja de entrada se ordenarán por orden alfabético según el asunto. En el ejemplo, 'Email 1' está de primero porque el caracter ASCII de '1' es menor que el de '2' y '3'.

![Imagen 18](./img/18.png)

## 19. Ver papelera
Puedes ver todos los correos que has borrado. Desde esta ventana, puedes eliminar permanentemente el primer correo de la lista con la opción "Delete", o vaciar la papelera completamente con la opción "Empty Trash".

![Imagen 19](./img/19.png)

## 20. Buscar correo en la papelera
Puedes buscar correos en la papelera utilizando palabras clave en el asunto.

![Imagen 20](./img/20.png)

## 21. Ver los contactos del usuario
Aquí puedes ver todos los contactos del usuario con correo mitzep@edd.com

![Imagen 21](./img/21.png)

## 22. Programar un correo
Aquí se programa un correo, que será enviado al usuario lgarcia@edd.com

![Imagen 22](./img/22.png)

## 23. Reporte de correos recibidos (Inbox)
Aquí se muestra el reporte de los correos recibidos por el usuario mitzep@edd.com

![Imagen 23](./img/23.png)

## 24. Reporte de la lista de contactos
Aquí se muestra el reporte de la lista de contactos del usuario mitzep@edd.com.

![Imagen 24](./img/24.png)

## 25. Reporte de papelera
Aquí se muestra el reporte de la papelera del usuario mitzep@edd.com.

![Imagen 25](./img/25.png)

## 26. Reporte de correos programados
Aquí se muestra el reporte de los correos programados del usuario mitzep@edd.com.

![Imagen 26](./img/26.png)

## 27. Reporte de borradores
Aquí se muestra el reporte de los correos guardados como borradores. Su reporte es un Árbol AVL.

![Imagen 27](./img/27.png)
![Imagen 27.1](./img/27.1.png)

## 28. Reporte de correos favoritos
Aquí se muestra el reporte de los correos marcados como favoritos. Su reporte es un Arbol B de grado 5.

![Imagen 28](./img/28.png)
![Imagen 28.1](./img/28.1.png)

## 29. Borrar contacto
Aquí se muestra la ventana para borrar un contacto de la lista del usuario. Añade el correo del contacto que desea eliminar.

![Imagen 29](./img/29.png)


## 30. Control de login (loginControl)

Interfaz en donde se puede ver el historial de logins realizados en el sistema, mostrando detalles como el usuario que inició sesión, la hora y fecha del login, y posiblemente la dirección IP desde donde se realizó el acceso.

![Imagen 30](./img/30.png)

## 31. Correos privados
 
Interfaz que permite a los usuarios gestionar y visualizar sus correos privados, ofreciendo opciones para organizar, buscar y leer estos mensajes de manera segura.

![Imagen 31](./img/31.png)

## 32. Nueva interfaz para usuario Root

Nueva interfaz gráfica para el usuario root, mejorando la experiencia de administración del sistema con nuevas funcionalidades como el de cargar contactos y visualizar las relaciones.

![Imagen 32](./img/32.png)

## 33. Nueva interfaz para Usuarios

Nueva interfaz gráfica para usuarios normales, optimizando la navegación y gestión de correos, contactos y otras funcionalidades del sistema.

![Imagen 33](./img/33.png)

## 34. Grafo de contactos

En este reporte, se puede visualizar un grafo que representa las conexiones entre los usuarios y sus contactos, facilitando la comprensión de las relaciones y la estructura de la red de contactos dentro del sistema.

![Imagen 34](./img/34.png)

## 35. Reporte de correos enviados (Blockchain)

Este reporte muestra una representación gráfica de la cadena de bloques (blockchain) que almacena los correos enviados por el usuario. Cada bloque contiene información sobre un correo específico, incluyendo detalles como el remitente, destinatario, asunto y contenido. La visualización permite entender cómo se organizan y aseguran los correos en la cadena de bloques, destacando la integridad y seguridad de los datos almacenados.

![Imagen 35](./img/35.png)

## 36. Reporte de Merkle Tree

Representa los correos privados de cada usuario en una estructura de árbol de Merkle, donde cada hoja del árbol corresponde a un correo privado. Este reporte permite visualizar cómo se organizan y verifican los correos privados dentro del árbol, destacando la integridad y seguridad de los datos mediante el uso de hashes criptográficos.

![Imagen 36](./img/36.png)
