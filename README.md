# GymFit Manager · Distribución de la aplicación

Tarea del Tema 11 de Desarrollo de Interfaces (2.º DAM, MEDAC).
**Alumno:** Sergio Mitchell Bocero (sergiomitbo)

## Descarga

**Instalador para Windows:** [GymFitManager-Setup-1.0.exe](https://github.com/sergiomitbo/gymfit-distribucion-sergiomitbo/releases/latest/download/GymFitManager-Setup-1.0.exe)
(publicado en [GitHub Releases](https://github.com/sergiomitbo/gymfit-distribucion-sergiomitbo/releases))

**JAR firmado:** [`distribucion/gymfit-manager.jar`](distribucion/gymfit-manager.jar) (necesita la carpeta `distribucion/lib` a su lado)

## Contenido del repositorio

```
src/                          -> código de GymFit Manager (JavaFX + FXML de Scene Builder)
pom.xml                       -> configuración de Maven para generar el JAR
distribucion/
├── gymfit-manager.jar        -> JAR ejecutable firmado
├── verificacion-firma.txt    -> salida de jarsigner -verify
├── lib/                      -> librerías de JavaFX que usa el JAR
├── GymFitManager.exe         -> ejecutable creado con Launch4j
├── launch4j-gymfit.xml       -> configuración de Launch4j
├── gymfit-instalador.iss     -> script de Inno Setup
├── empaquetar.bat            -> comandos para copiar el JAR, firmarlo y crear el JRE
├── gymfit.ico                -> icono de la aplicación
├── licencia.txt              -> licencia que muestra el instalador
└── linux/instalar.sh         -> script que usa checkinstall para crear el .deb
capturas/                     -> capturas del proceso y de la prueba
```

---

## 1. JAR ejecutable

El proyecto es de Maven, así que el JAR se genera con `mvn clean package` (en IntelliJ: panel Maven → Lifecycle → `clean` y `package`).
En el `pom.xml` he añadido dos plugins:

- **maven-jar-plugin**: escribe en el `MANIFEST.MF` la clase con el método `main` (`Main-Class`) y la lista de librerías (`Class-Path: lib/...`).
- **maven-dependency-plugin**: copia las librerías de JavaFX a `target/lib`.

Los ficheros `main.fxml` y `estilos.css` están en `src/main/resources`, así que Maven los mete dentro del JAR automáticamente.

**¿Por qué la clase `Launcher`?** Si la clase `main` del JAR hereda de `Application` (como `App`), al ejecutar `java -jar` sale el error *«JavaFX runtime components are missing»*. Por eso el manifest apunta a `Launcher`, una clase normal que solo llama a `App.main()`.

Después copio `target\gymfit-manager.jar` y `target\lib` a la carpeta `distribucion` (es el primer paso de `empaquetar.bat`).

Para probarlo: `java -jar gymfit-manager.jar` o doble clic, siempre con la carpeta `lib` al lado.

![JAR ejecutándose](capturas/01-jar-ejecutandose.png)

## 2. Firma digital con jarsigner

Los comandos están en `empaquetar.bat`. El keystore (`C:\claves\gymfit.jks`) y su contraseña (`C:\claves\contrasena.txt`) están **fuera del repositorio**. La contraseña no aparece en ningún comando ni fichero del repo: el script la carga en la variable de entorno `GYMFIT_PASS` y `keytool`/`jarsigner` la leen con la opción `-storepass:env`.

```
keytool -genkeypair -keyalg DSA -keysize 2048 -validity 365 -alias gymfit -keystore C:\claves\gymfit.jks -dname "CN=Sergio Mitchell Bocero, OU=2 DAM, O=MEDAC, C=ES" -storepass:env GYMFIT_PASS -keypass:env GYMFIT_PASS
jarsigner -keystore C:\claves\gymfit.jks -storepass:env GYMFIT_PASS distribucion\gymfit-manager.jar gymfit
jarsigner -verify -verbose -certs distribucion\gymfit-manager.jar
```

| Concepto | Qué es |
|---|---|
| **Keystore** | Fichero protegido con contraseña (`gymfit.jks`) que guarda mis claves: la clave privada con la que firmo y el certificado con la clave pública. Lo creo con `keytool`. **No se sube al repositorio** (está en el `.gitignore`), porque quien lo tenga podría firmar en mi nombre. |
| **Alias** | Nombre que identifica cada par de claves dentro del keystore. Un keystore puede guardar varias claves; con el alias (`gymfit`) le digo a `jarsigner` cuál usar. |
| **Fichero .SF** | *Signature File* (`META-INF/GYMFIT.SF`). Contiene un resumen (hash SHA-384) del manifest y de cada fichero del JAR. Si alguien modifica una clase, su hash ya no coincide y la verificación falla. |
| **Fichero .DSA** | Bloque de firma (`META-INF/GYMFIT.DSA`). Contiene la firma del fichero `.SF` hecha con mi clave privada y mi certificado con la clave pública, para que cualquiera pueda comprobarla. Se llama `.DSA` porque la clave es de tipo DSA (con una clave RSA se llamaría `.RSA`). |

Al verificar sale `jar verified.` con un aviso de que el certificado es **autofirmado**: es normal, porque no lo ha emitido una autoridad de certificación (eso cuesta dinero), pero la firma sigue garantizando que el JAR no se ha modificado.

Resultado de la verificación (completo en [`distribucion/verificacion-firma.txt`](distribucion/verificacion-firma.txt)):

```
      X.509, CN=Sergio Mitchell Bocero, OU=2 DAM, O=MEDAC, C=ES
      Signature algorithm: SHA256withDSA, 2048-bit key
jar verified.
```

Dentro del JAR firmado aparecen los ficheros `META-INF/GYMFIT.SF` y `META-INF/GYMFIT.DSA`.

## 3. Ejecutable EXE con Launch4j

| Pestaña | Ajuste |
|---|---|
| Basic | Output file: `distribucion\GymFitManager.exe` · Jar: `distribucion\gymfit-manager.jar` · Icon: `distribucion\gymfit.ico` |
| Header | Header type: **GUI** (así no se abre una ventana de consola detrás) |
| JRE | JRE paths: `jre;%JAVA_HOME%;%PATH%` · Min JRE version: **21** |

En la ruta del JRE pongo primero `jre`: el instalador lleva un JRE 21 en esa carpeta, así la aplicación funciona aunque el ordenador de recepción no tenga Java instalado. Ese JRE lo creo con `jlink`, solo con los módulos que necesita JavaFX (último paso de `empaquetar.bat`):

```
jlink --add-modules java.base,java.desktop,java.logging,java.xml,java.scripting,jdk.unsupported --strip-debug --no-header-files --no-man-pages --output distribucion\jre
```

La configuración está guardada en `distribucion/launch4j-gymfit.xml` (las rutas son relativas a esa carpeta). Se puede abrir en Launch4j y pulsar el botón de construir, o construir desde consola con `launch4jc.exe distribucion\launch4j-gymfit.xml`, que es lo que hace `empaquetar.bat`:

```
launch4j: Compiling resources
launch4j: Linking
launch4j: Wrapping
launch4j: Successfully created ...\distribucion\GymFitManager.exe
```

## 4. Asistente de instalación con Inno Setup

El script es `distribucion/gymfit-instalador.iss`. Se puede abrir en Inno Setup y hacer *Build → Compile*, o compilar desde consola con `ISCC.exe distribucion\gymfit-instalador.iss` (lo hace `empaquetar.bat`). El instalador sale en `distribucion/salida/GymFitManager-Setup-1.0.exe` (27 MB, porque lleva el JRE dentro):

- **Datos:** GymFit Manager, versión 1.0, editor Sergio Mitchell Bocero.
- **Carpeta:** `Program Files\GymFit Manager`, y el usuario puede cambiar la ruta.
- **Ficheros:** `GymFitManager.exe`, `gymfit-manager.jar`, la carpeta `lib` y la carpeta `jre`.
- **Licencia:** `licencia.txt`, que hay que aceptar para continuar.
- **Idiomas:** español e inglés.
- **Al terminar:** casilla para ejecutar GymFit Manager y acceso directo en el menú Inicio (y opcional en el escritorio).
- Inno Setup añade solo el **desinstalador**.

```
Successful compile (37,875 sec). Resulting Setup program filename is:
...\distribucion\salida\GymFitManager-Setup-1.0.exe
```

## 5. Paquete Linux (.deb) con checkinstall

Proceso en Ubuntu (o en una máquina virtual con Ubuntu):

1. Instalar lo necesario: `sudo apt-get install checkinstall openjdk-21-jdk maven`
2. Generar el JAR **en Linux** con `mvn clean package` (las librerías de JavaFX cambian según el sistema operativo) y copiar `gymfit-manager.jar`, `lib/` e `instalar.sh` a una misma carpeta.
3. Usar el script `distribucion/linux/instalar.sh`, que copia `gymfit-manager.jar` y `lib/` a `/opt/gymfit-manager` y crea el lanzador `/usr/local/bin/gymfit-manager` (`java -jar /opt/gymfit-manager/gymfit-manager.jar`).
4. Ejecutar checkinstall, que ejecuta ese script, apunta los ficheros que se copian y con ellos crea el `.deb`:
   ```
   sudo checkinstall --pkgname=gymfit-manager --pkgversion=1.0 --requires=openjdk-21-jre ./instalar.sh
   ```
5. Resultado: `gymfit-manager_1.0-1_amd64.deb`.

### Comandos para gestionar el paquete

| Acción | Comando | Qué hace |
|---|---|---|
| Instalar | `sudo dpkg -i gymfit-manager_1.0-1_amd64.deb` | Instala el paquete desde el fichero `.deb`. No descarga dependencias; si falta alguna, se arregla con `sudo apt-get install -f`. |
| Desinstalar | `sudo apt-get remove gymfit-manager` | Quita el programa, pero deja sus ficheros de configuración por si se vuelve a instalar. |
| Limpiar | `sudo apt-get clean` | Vacía la caché de paquetes descargados (`/var/cache/apt/archives`) para liberar espacio. No desinstala nada. |
| Purgar | `sudo apt-get purge gymfit-manager` | Quita el programa **y** sus ficheros de configuración. No queda nada. |

Para comprobar si está instalado: `dpkg -l | grep gymfit`.

## 6. Distribución y prueba en un equipo limpio

El instalador está publicado en **GitHub Releases** (enlace arriba). Lo he probado en **Windows Sandbox**, una máquina virtual ligera que trae Windows 11 Pro: cada vez que se abre es un Windows recién instalado y **sin Java**. Dentro de la sandbox descargué el instalador desde el enlace de la Release, lo instalé con el asistente, abrí la aplicación y la desinstalé.

| Paso | Captura |
|---|---|
| Aceptar la licencia | ![Licencia](capturas/08-vm-licencia.png) |
| Elegir la ruta de instalación (`C:\Program Files\GymFit Manager`, se puede cambiar con *Examinar*) | ![Ruta](capturas/09-vm-ruta.png) |
| Resumen antes de instalar | ![Listo](capturas/10-vm-listo.png) |
| Progreso de la instalación | ![Progreso](capturas/11-vm-progreso.png) |
| Finalizar con «Ejecutar GymFit Manager» marcado | ![Finalizar](capturas/12-vm-finalizar.png) |
| La aplicación arranca (con el JRE que lleva el instalador) | ![App](capturas/13-vm-app.png) |
| Aparece en Configuración → Aplicaciones (y no hay ningún Java instalado) | ![Aplicaciones](capturas/14-vm-aplicaciones.png) |
| Desinstalar desde Configuración → Aplicaciones | ![Desinstalar](capturas/15-vm-desinstalar.png) |
| Desinstalación completada (ya no aparece en la lista) | ![Desinstalada](capturas/16-vm-desinstalada.png) |

---

## Uso de IA

He usado Claude (IA) para:

- Resolver dudas sobre cómo generar el JAR con Maven y por qué hace falta la clase `Launcher`.
- Crear el icono y el texto de la licencia.
- Preparar `empaquetar.bat`, la configuración de Launch4j, el script de Inno Setup e `instalar.sh`, y ejecutarlos en mi ordenador.
- Redactar este README (explicaciones de keystore, alias, `.SF` y `.DSA`, y la tabla de comandos de Linux).

---

## Sobre la aplicación (Tarea 6-7)

Rediseño en JavaFX de la pantalla de alta de socios de GymFit Manager. La vista está hecha en FXML (`main.fxml`) con Scene Builder.
Para ejecutarla desde el código: `mvn clean javafx:run` (JDK 21).
