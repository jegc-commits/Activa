# ACTIVA

**Activación de Clubes y Talleres Institucionales para la Vida Académica**

![Flutter](https://img.shields.io/badge/Flutter-Dart%203-02569B?logo=flutter&logoColor=white)
![Plataforma](https://img.shields.io/badge/Plataforma-Android%20%7C%20Web-3DDC84)
![Base de datos](https://img.shields.io/badge/Base%20de%20datos-Supabase%20%2B%20SQLite-3ECF8E)
![Idiomas](https://img.shields.io/badge/Idiomas-ES%20%7C%20EN%20%7C%20FR-blue)
![Licencia](https://img.shields.io/badge/Licencia-MIT-lightgrey)

Aplicación móvil de la Universidad Tecnológica del Norte de Guanajuato (UTNG) para gestionar los clubes y talleres paraescolares. El alumnado consulta las actividades, se inscribe, lleva el seguimiento de su participación y recibe avisos. Las y los instructores pasan lista y se comunican con sus grupos. La Coordinación de Paraescolares administra todo el ciclo y genera reportes.

Proyecto de la asignatura **Desarrollo de Aplicaciones Móviles** (Ingeniería en Tecnologías de la Información e Innovación Digital, TSU en Desarrollo de Software Multiplataforma).

| | |
|---|---|
| **Equipo** | María Guadalupe Rodríguez Bárcenas · José Emmanuel García Calvillo |
| **Docente** | Anastacio Rodríguez García |
| **Versión** | 1.0.0 (compilación 1) |
| **Identificador Android** | `mx.utng.activa` |

---

## Contenido

1. [Descarga rápida](#descarga-rápida)
2. [¿Qué hace la app?](#qué-hace-la-app)
3. [Pantallas principales](#pantallas-principales)
4. [Tecnologías](#tecnologías)
5. [Estructura del proyecto](#estructura-del-proyecto)
6. [Base de datos](#base-de-datos)
7. [Instalación para desarrollo](#instalación-para-desarrollo)
8. [Configurar Supabase](#configurar-supabase)
9. [Generar el APK de release](#generar-el-apk-de-release)
10. [Publicar el APK en GitHub Releases](#publicar-el-apk-en-github-releases)
11. [Versión web](#versión-web)
12. [Pruebas](#pruebas)
13. [Permisos y privacidad](#permisos-y-privacidad)
14. [Seguridad del repositorio](#seguridad-del-repositorio)
15. [Solución de problemas](#solución-de-problemas)
16. [Registro de cambios](#registro-de-cambios)
17. [Documentación adicional](#documentación-adicional)
18. [Licencia](#licencia)

---

## Descarga rápida

| Qué | Dónde |
|---|---|
| APK para Android (versión 1.0.0) | https://github.com/jegc-commits/Activa/releases/download/v1.0.0/ACTIVA-v1.0.0.apk |
| Todas las versiones | https://github.com/jegc-commits/Activa/releases |
| Versión web | https://marbrc.github.io/Activa/ |

**SHA-256 del APK 1.0.0**

```
f248942ac7ef166d260e42730195d943fb84a3ee4a6e4f0a31958b19e8f7da84
```

### Instalar el APK en el celular

1. Abre el enlace de descarga desde el navegador del celular.
2. Descarga `ACTIVA-v1.0.0.apk` (unos 74 MB).
3. Si Android lo pide, permite la instalación desde ese navegador. Solo es necesario para este archivo.
4. Abre el archivo descargado y toca **Instalar**.
5. Abre ACTIVA e inicia sesión o crea tu cuenta.

### Comprobar que el archivo no fue modificado (opcional)

En Windows (PowerShell):

```powershell
certutil -hashfile ACTIVA-v1.0.0.apk SHA256
```

En Linux o macOS:

```bash
sha256sum ACTIVA-v1.0.0.apk
```

El resultado debe coincidir con el SHA-256 de arriba.

---

## ¿Qué hace la app?

ACTIVA tiene tres roles. Cada uno ve solo lo que le corresponde.

| Rol | Cómo obtiene su cuenta | Qué puede hacer |
|---|---|---|
| **Alumno** | Se registra desde *Crear cuenta* | Explorar actividades con buscador y filtros por categoría, ver el detalle de cada taller, inscribirse y darse de baja, guardar favoritos, descargar su comprobante de inscripción (con código QR y folio) y su constancia en PDF, consultar su progreso, recibir avisos, chatear con su club y contestar encuestas. |
| **Instructor** | Lo da de alta el administrador, con contraseña temporal que debe cambiar en su primer acceso | Ver sus grupos y alumnos, pasar lista por fecha, editar listas ya guardadas, consultar el historial de asistencia, publicar avisos, enviar solicitudes al administrador y usar el chat del grupo. |
| **Administrador** | Lo da de alta otro administrador | Crear, editar, desactivar y eliminar talleres (con validación de traslapes de horario y lugar), gestionar instructores, alumnos y administradores, atender solicitudes, publicar avisos generales, administrar categorías y especialidades, abrir o cerrar inscripciones y bajas del periodo escolar y exportar reportes en PDF, Word y Excel. |

### Sesiones: cómo se mide la participación

La asistencia se mide en **sesiones por día**. Cada día en que el instructor marca a un alumno como presente en un taller, se suma **1 sesión**. Las sesiones se acumulan, **no tienen límite ni meta**, y volver a guardar la lista del mismo día no duplica la sesión. Con ellas se genera la *Constancia de sesiones* en PDF.

### Periodo escolar

El administrador puede abrir o cerrar las **inscripciones** y las **bajas** del periodo. El estado se guarda en la base de datos y aplica a todos los usuarios: cuando las inscripciones están cerradas, el alumno ve el aviso "Las inscripciones están cerradas por el momento" y no puede inscribirse; lo mismo pasa con las bajas.

### Tres idiomas

Toda la interfaz está en **español, inglés y francés** y cambia al instante desde *Perfil > Configuración > Idioma*. Los textos que escriben las personas (nombres de talleres, avisos, mensajes del chat) se muestran tal como se capturaron.

### Manuales de usuario

Cada rol tiene su manual de usuario dentro de la app, con botón para descargar el PDF completo en formato APA 7:

| Rol | Dónde está |
|---|---|
| Alumno | *Perfil > Ayuda y soporte > Manual de usuario* (`/perfil/manual`) |
| Instructor | *Perfil > Manual de usuario* (`/instructor/manual`) |
| Administrador | *Perfil > Manual de usuario* (`/admin/manual`) |

Los PDF están en `assets/manuales/`.

### Documentos que genera la app

- Comprobante de inscripción con código QR y folio.
- Constancia de sesiones.
- Reportes del administrador en PDF, Word y Excel (por ejemplo, inscripciones por taller y alumnos con sesiones).

---

## Pantallas principales

| Rol | Pantallas |
|---|---|
| Todos | Carga, bienvenida, iniciar sesión, crear cuenta, olvidé mi contraseña, cambiar contraseña, foto de perfil |
| Alumno | Inicio, explorar, detalle del taller, inscripción exitosa, mis talleres, avisos, encuestas, perfil, editar perfil, ayuda y manual |
| Instructor | Inicio, grupos, asistencia (pasar lista), historial, avisos, solicitudes, perfil y manual |
| Administrador | Panel, talleres (nuevo y editar), instructores, alumnos, administradores, solicitudes, seguimiento, reportes, catálogos y manual |

---

## Tecnologías

| Área | Herramienta |
|---|---|
| Lenguaje y framework | Flutter y Dart (Material 3), Dart SDK `^3.13.5` |
| Navegación | `go_router` |
| Estado | `provider` |
| Base de datos en la nube | Supabase (PostgreSQL) con `supabase_flutter` |
| Base de datos local | SQLite con `sqflite`, `sqflite_common_ffi` y `sqflite_common_ffi_web` |
| Documentos | `pdf`, `archive` y `file_saver` (PDF, Word y Excel) |
| Notificaciones | `flutter_local_notifications` (se muestran en el momento, no se programan) |
| Imágenes y QR | `image_picker`, `qr_flutter` |
| Contraseñas | `crypto` (SHA-256 con sal) |
| Internacionalización | `flutter_localizations`, `intl` y un diccionario propio de traducciones |
| Íconos de la app | `flutter_launcher_icons` |
| Compartir y enlaces | `share_plus`, `url_launcher` |
| Chat | `emoji_picker_flutter` |

---

## Estructura del proyecto

```
lib/
  main.dart, aplicacion.dart
  nucleo/
    tema/            colores, tipografía Century y transiciones
    rutas/           rutas con go_router (/carga, /bienvenida, /alumno, /instructor, /admin ...)
    componentes/     botones, tarjetas, logo, fondo de olas, avisos, estructuras
    servicios/       documentos, notificaciones y sonidos
    utilidades/      traducciones, validadores y formateadores
  datos/
    estado_app.dart  estado central de la app (EstadoApp)
    sesion.dart      sesión de usuario
    almacen_cuentas.dart
    bd/              base local SQLite y repositorio
  modelos/           Taller, Categoría, Inscripción, Alumno, Instructor ...
  modulos/
    autenticacion/   carga, bienvenida, inicio de sesión, registro, recuperar contraseña
    alumno/          inicio, explorar, detalle, mis talleres, avisos, perfil, ayuda
    instructor/      grupos, asistencia, avisos, solicitudes, historial
    administrador/   panel, talleres, personas, reportes, catálogos
    chat/            chats grupales
    ayuda/           manual de usuario dentro de la app
    perfil/          editar perfil y foto
assets/              imágenes, fuentes, sonidos, manuales en PDF e ícono de la app
android/             configuración de Android (firma, manifiesto)
web/ y docs/         versión web y su compilación para GitHub Pages
tool/                scripts para generar la base y datos de prueba
test/                pruebas automáticas
fastlane/metadata/   fichas de tienda (F-Droid)
supabase_esquema.sql tablas, datos iniciales y políticas de la base en la nube
```

---

## Base de datos

ACTIVA guarda sus datos en **Supabase (PostgreSQL)** y mantiene una copia local en el dispositivo con SQLite. El esquema completo está en `supabase_esquema.sql`.

| Tabla | Para qué sirve |
|---|---|
| `usuarios` | Alumnos, instructores y administradores (rol, datos de contacto, sal y hash de la contraseña) |
| `categorias` | Categorías de los talleres (deportes, cultura, recreativa, otros) |
| `especialidades_alumno` | Catálogo de especialidades del alumnado |
| `talleres` | Datos de cada taller, cupo, lugar, instructor y foto |
| `horarios` | Días y horas de cada taller |
| `aprendizajes` | Lo que se aprende en cada taller |
| `inscripciones` | Inscripciones con folio, estado y fecha |
| `asistencias` | Asistencia por taller, fecha y alumno |
| `roster` | Alumnos asignados a cada taller |
| `bajas` | Conteo de bajas por taller |
| `favoritos` | Talleres guardados como favoritos |
| `avisos` | Avisos de talleres y generales |
| `mensajes` y `chats_estado` | Mensajes del chat grupal y su estado |
| `encuestas` | Encuestas de los clubes |
| `solicitudes` | Solicitudes del instructor al administrador |
| `horas_validadas` | Alumnos con constancia emitida (el nombre viene de una versión anterior; hoy se miden sesiones) |
| `reportes` | Historial de reportes generados |
| `contadores` | Consecutivos (`folio`, `usuario`) y los interruptores del periodo (`inscripciones_abiertas`, `bajas_permitidas`) |

Más detalle en `BASE_DATOS.md`.

---

## Instalación para desarrollo

### Requisitos

- Flutter estable (versión compatible con Dart `^3.13.5`) y Android SDK.
- Un celular Android o un emulador. También funciona en Chrome o Edge.
- Android 5.0 (API 21) o superior. Confirma el valor exacto en `minSdk` dentro de `android/app/build.gradle.kts`.

### Pasos

```bash
git clone https://github.com/jegc-commits/Activa.git
cd Activa/Activa-main            # carpeta que contiene pubspec.yaml
flutter pub get
dart run flutter_launcher_icons  # genera el ícono con el logo
flutter run                      # en un celular o emulador
flutter run -d chrome            # en el navegador
```

Después de cambiar assets o paquetes usa **Stop y Run completo**, no hot reload.

Todos los comandos se ejecutan en la carpeta donde está `pubspec.yaml`.

### Primer acceso

- El **administrador inicial** lo crea `supabase_esquema.sql`. Cambia su contraseña en el primer acceso y no la publiques en el repositorio.
- Los **instructores** los da de alta el administrador. La app muestra una contraseña temporal que se entrega a la persona y que debe cambiar al entrar (*Crea tu contraseña*).
- Los **alumnos** se registran desde *Crear cuenta*.

### Datos de prueba

El script `tool/datos_prueba.dart` y `tool/generar_base.dart` generan una base local con datos de ejemplo. Los archivos resultantes (`activa_datos_prueba.sqlite`) están en `.gitignore` y no se suben.

---

## Configurar Supabase

1. Crea un proyecto en https://supabase.com.
2. En **SQL Editor**, ejecuta el contenido de `supabase_esquema.sql`. Crea las tablas, los datos iniciales y las políticas de acceso.
3. Copia la URL del proyecto y la clave *publishable* en `lib/main.dart` (`_supabaseUrl` y `_supabaseAnonKey`).
4. Ejecuta la app. Si una tabla no aparece, revisa [Solución de problemas](#solución-de-problemas).

> **Nota de seguridad.** Las políticas de `supabase_esquema.sql` permiten leer y escribir con la clave pública porque es un proyecto escolar. Para producción real conviene migrar a Supabase Auth y políticas por usuario.

---

## Generar el APK de release

El APK de release es el que se distribuye. **No uses el APK de debug** para entregar.

1. **Crea tu llave de firma** una sola vez y guárdala fuera del repositorio. En Windows, si `keytool` no se reconoce, usa la ruta completa del JDK:

   ```powershell
   & "C:\Program Files\Java\jdk-17\bin\keytool.exe" -genkey -v -keystore activa-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias activa -storepass TU_CONTRASENA -keypass TU_CONTRASENA -dname "CN=Tu Nombre, OU=UTNG, O=UTNG, L=Dolores Hidalgo, ST=Guanajuato, C=MX"
   ```

   Usa una contraseña de al menos 6 caracteres, **solo con letras sin acento, ñ ni símbolos raros** y números.

2. **Crea `android/keystore.properties`** con tus datos reales (copia de `keystore.properties.example`). Este archivo y el `.jks` **nunca se suben a GitHub**:

   ```properties
   storeFile=C:/ruta/a/activa-release.jks
   storePassword=TU_CONTRASENA
   keyAlias=activa
   keyPassword=TU_CONTRASENA
   ```

3. **Compila** en la carpeta donde está `pubspec.yaml`:

   ```bash
   flutter build apk --release
   ```

   El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

4. **Renombra y calcula la huella**:

   ```powershell
   copy build\app\outputs\flutter-apk\app-release.apk ACTIVA-v1.0.0.apk
   certutil -hashfile ACTIVA-v1.0.0.apk SHA256
   ```

5. Para Google Play se usa un paquete AAB firmado:

   ```bash
   flutter build appbundle --release
   ```

La ficha técnica del APK (versión, fecha de compilación, llave de firma, permisos y su justificación) está en `FICHA_TECNICA.md`.

---

## Publicar el APK en GitHub Releases

1. Entra al repositorio y abre **Releases > Draft a new release** (o edita el release existente).
2. Elige o crea la etiqueta `v1.0.0` y pon el título `ACTIVA v1.0.0`.
3. En la descripción escribe la versión, la fecha de compilación y el **SHA-256** del APK.
4. Arrastra `ACTIVA-v1.0.0.apk` a **Attach binaries**.
5. Pulsa **Publish release** (o **Update release**).
6. Prueba el enlace de descarga desde una ventana de incógnito, sin sesión iniciada.

El enlace directo queda así: `https://github.com/jegc-commits/Activa/releases/download/v1.0.0/ACTIVA-v1.0.0.apk`

---

## Versión web

La versión web se compila a la carpeta `docs/` y se publica con **GitHub Pages**: https://marbrc.github.io/Activa/

El flujo `.github/workflows/deploy-docs.yml` compila Flutter Web y actualiza `docs/` cada vez que se hace push a `main` (también se puede lanzar a mano desde la pestaña *Actions*). Para compilar manualmente:

```bash
flutter build web
```

---

## Pruebas

```bash
flutter test
```

| Archivo | Qué prueba |
|---|---|
| `test/base_datos_test.dart` | Creación y consultas de la base de datos local |
| `test/repro_taller_test.dart` | Reproducción y validación de la creación de talleres |

Además, el proyecto se probó en un dispositivo Android real: inicio de sesión, registro, creación de talleres e instructores, inscripción con comprobante, baja, pase de lista y reportes.

---

## Permisos y privacidad

### Permisos de Android

| Permiso | Para qué se usa |
|---|---|
| `INTERNET` | Conectarse a la base de datos en la nube y enviar el código de recuperación de contraseña |
| `CAMERA` | Tomar la foto de perfil (opcional; también se puede elegir de la galería) |
| `POST_NOTIFICATIONS` | Mostrar avisos de talleres, cambios de horario y recordatorios (Android 13 o posterior) |
| `VIBRATE` | Vibrar al recibir una notificación |
| `WRITE_EXTERNAL_STORAGE` (solo hasta Android 9) | Guardar PDF, Word y Excel en el dispositivo |

La app **no** solicita SMS, contactos, ubicación, micrófono ni accesibilidad. Se retiraron `SCHEDULE_EXACT_ALARM` y `RECEIVE_BOOT_COMPLETED` porque la app no programa alarmas.

### Privacidad

- **Qué datos usa:** nombre y apellidos, matrícula, grupo, especialidad, correo, teléfono y foto de perfil (los dos últimos opcionales), inscripciones, asistencias, favoritos, avisos, mensajes del chat y respuestas de encuestas.
- **Para qué:** solo para el funcionamiento de la app.
- **Dónde se guardan:** en Supabase y en una copia local del dispositivo. Las contraseñas se guardan con hash y sal, nunca en texto plano.
- **Qué no hace:** no tiene anuncios, no vende ni comparte datos con terceros y no incluye telemetría de seguimiento.
- **Tus derechos:** puedes corregir tus datos en *Editar perfil* y pedir a la Coordinación de Paraescolares que elimine tu cuenta.

La política completa está en `PRIVACY.md`.

---

## Seguridad del repositorio

Antes de subir cambios, revisa esta lista:

- [ ] El `.gitignore` excluye `*.jks`, `*.keystore`, `keystore.properties`, `.env`, `*.apk`, `*.sqlite` y `*.db`.
- [ ] No hay contraseñas, llaves privadas ni tokens en el código ni en el historial de Git.
- [ ] `keystore.properties.example` tiene solo valores de ejemplo, no contraseñas reales.
- [ ] `supabase_esquema.sql` no contiene contraseñas en texto plano en sus comentarios.
- [ ] Los datos de prueba no incluyen datos reales de personas.
- [ ] El APK se publica en **Releases**, no dentro del repositorio.

Si una contraseña o llave llegó a subirse, no basta con borrar el archivo en un commit nuevo: hay que **cambiar la credencial** y limpiar el historial siguiendo la guía de GitHub.

---

## Solución de problemas

| Problema | Causa y solución |
|---|---|
| `Could not find the table 'public.contadores' in the schema cache` (PGRST205) | La tabla no existe en Supabase. Ejecuta `supabase_esquema.sql` o el script de la tabla `contadores` y después `notify pgrst, 'reload schema';` |
| Los interruptores de inscripciones o bajas no se guardan | Falta la tabla `contadores` o su política de acceso (ver el punto anterior) |
| `keytool` no se reconoce | Usa la ruta completa del JDK, por ejemplo `C:\Program Files\Java\jdk-17\bin\keytool.exe` |
| `Password is not ASCII` al crear la llave | La contraseña tiene ñ, acentos o símbolos no ASCII. Usa solo letras sin acento y números |
| `keytool` repite las preguntas sin terminar | Confirma con `yes`, no con `si` (está en inglés) |
| `flutter pub get` falla | Estás en la carpeta equivocada. Entra a la que contiene `pubspec.yaml` |
| `Extension methods can't be used in constant expressions` | Hay un `const` que usa `.tr`. Cámbialo por `final` |
| Aviso de *Kotlin Gradle Plugin* al compilar | Es solo una advertencia de plugins de terceros. No impide generar el APK |
| *No se pudo guardar el taller. Revisa la conexión.* | El celular no tiene internet o Supabase no responde. Verifica la conexión e intenta de nuevo |

---

## Registro de cambios

### Versión 1.0.0

- **Sesiones por día:** se sustituyeron las horas por sesiones (1 por día de asistencia, acumulables y sin límite). Se eliminó la meta de 60 horas y el campo de horas por sesión de los talleres. Se actualizaron la vista de alumnos del administrador, la constancia en PDF, las preguntas frecuentes y los datos de prueba.
- **Tres idiomas:** traducción completa a español, inglés y francés con redibujado inmediato al cambiar de idioma; fechas, plurales y tipos de aviso respetan el idioma elegido.
- **Manuales de usuario** de alumno, instructor y administrador (APA 7), dentro de la app y descargables en PDF, cada uno con su propia ruta.
- **Periodo escolar real:** los interruptores *Inscripciones abiertas* y *Permitir bajas* ahora se guardan para todos los usuarios y bloquean la inscripción y la baja.
- **Logo de la app** configurado para el APK y la web.
- **APK de release firmado** con llave propia, publicado en GitHub Releases con su SHA-256.
- **Permisos mínimos:** se quitaron `SCHEDULE_EXACT_ALARM` y `RECEIVE_BOOT_COMPLETED`.
- **Documentación** reescrita: README, política de privacidad y ficha técnica.
- **Correcciones:** los chips de categoría del inicio filtran en *Explorar*; los tipos de aviso se detectan en cualquier idioma; se limpiaron importaciones y código sin uso; se corrigió un `const` con texto traducido en las notificaciones.

---

## Documentación adicional

| Archivo | Contenido |
|---|---|
| `BASE_DATOS.md` | Descripción de la base de datos |
| `PRIVACY.md` | Política de privacidad |
| `FICHA_TECNICA.md` | Ficha técnica del APK, permisos y su justificación |
| `supabase_esquema.sql` | Tablas, datos iniciales y políticas de la base en la nube |
| `BUILD_FDROID.md` | Notas para una publicación en F-Droid |
| `assets/manuales/` | Manuales de usuario en PDF |

---

## Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Consulta el archivo `LICENSE`.
