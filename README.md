# MediLink móvil

Cliente Flutter del paciente para consultar estudios de laboratorio. Repositorio público: [https://github.com/juanpablo362/MediLink_Movil](https://github.com/juanpablo362/MediLink_Movil).

La aplicación está en `medilinkmovil/`. El detalle de herramientas, versiones y configuración está en [docs/REPORTE_HERRAMIENTAS.md](docs/REPORTE_HERRAMIENTAS.md).

## Requisitos

- Flutter 3.50.1 (canal stable) con Dart 3.14.0. [Instalación de Flutter](https://docs.flutter.dev/get-started/install).
- JDK 17 o superior. En este desarrollo se usó Eclipse Temurin 21.0.13.1. Gradle 9.5 no arranca sin un JDK.
- Android SDK con plataforma API 36 y Android SDK Build-Tools. La app admite desde API 24.
- Un emulador Android o un teléfono con depuración USB. En Windows no se puede compilar el destino iOS.
- Git.

Comprueba el entorno:

```powershell
flutter doctor
java -version
```

`java -version` debe mostrar 17 o más. Si no aparece, instala un JDK y define `JAVA_HOME` con la carpeta raíz del JDK (la que contiene `bin`). En una terminal nueva:

```powershell
# Ejemplo. Sustituye la ruta por la de tu instalación.
[Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\ruta\al\jdk", "User")
```

Cierra y vuelve a abrir la terminal. Flutter también puede usar un JDK concreto sin tocar el registro:

```powershell
flutter config --jdk-dir="C:\ruta\al\jdk"
```

## Ejecutar

```powershell
cd medilinkmovil
flutter pub get
flutter devices
flutter run
```

Si hay varios dispositivos:

```powershell
flutter run -d <id>
```

El identificador sale en `flutter devices`.

## Conectar con la API

Configura la URL de MediLink, incluyendo `/api/v1`. Por ejemplo, con la API local en el puerto 5080 y un emulador Android:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5080/api/v1
```

Para un servidor desplegado:

```powershell
flutter run --dart-define=API_BASE_URL=https://tu-servidor/api/v1
```

1. Pulsa **Abrir con enlace** y pega el enlace personal generado por el laboratorio, o su token completo de 43 caracteres. Se aceptan las rutas `/r/<token>` y `/#/r/<token>`. Los antiguos códigos `demo-*` ya no son enlaces válidos.
2. **Estudios** muestra únicamente los resultados liberados y autorizados por ese enlace. Puedes buscar, abrir el detalle y actualizar la consulta desde la cabecera.
3. En el detalle, **Consultar PDF** obtiene el documento original. **Ver imágenes del estudio** descarga el DICOM y muestra sus píxeles si es compatible. Ambas pantallas permiten guardar o compartir el original por acción del usuario.
4. **Cuenta** muestra el nombre del paciente, vigencia del enlace y contacto real del laboratorio. El contrato público actual no incluye fecha de nacimiento, correo del paciente ni médico; esos campos se omiten.

La API verifica permisos y vigencia en cada descarga. La app mantiene la sesión en memoria y vuelve al acceso cuando vence o recibe una denegación. No sustituye errores de red por datos ficticios. La configuración de CORS, Android, el contrato y los límites del visor están en [docs/INTEGRACION_API.md](docs/INTEGRACION_API.md).

## Recorrido de demostración

**Explorar demostración**, o el formulario identificado como demostración, conservan las identidades ficticias `andrea` y `roberto` con cualquier contraseña no vacía. Otros nombres no vacíos abren Andrea. Este recorrido contiene estudios pendientes, PDF generado y un visor ilustrativo, y funciona sin API. Los avisos de este recorrido son locales de demostración. En una sesión real de paciente, los avisos remotos dependen de Firebase y del permiso del dispositivo. El alcance histórico del prototipo está en [docs/PROTOTIPO_FLUTTER.md](docs/PROTOTIPO_FLUTTER.md).

## Vista previa en navegador

Además de los destinos Android e iOS, se incluye web para revisar el mismo código Flutter en un navegador:

```powershell
cd medilinkmovil
flutter run -d chrome --web-port 4270 --dart-define=API_BASE_URL=http://127.0.0.1:5080/api/v1
```

La vista previa PDF en web usa PDF.js, que `printing` carga desde su CDN. Si no está disponible, la pantalla ofrece exportar el documento para abrirlo externamente.

La API debe permitir el origen exacto del navegador en CORS. Consulta la [guía de integración](docs/INTEGRACION_API.md).

## Distribución Android

Consulta la [guía de distribución y permisos](docs/DISTRIBUCION_ANDROID.md) para compilar, instalar y verificar el APK de evaluación.

## Pruebas

Desde `medilinkmovil/`:

```powershell
flutter analyze
flutter test
```

## Contexto del desarrollo

- [PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md) documenta el propósito, la arquitectura, las reglas y las decisiones del proyecto.
- [CURRENT_TASK.md](docs/CURRENT_TASK.md) establece qué incluye el incremento, sus límites y sus criterios verificables.
- [IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) organiza los pasos, dependencias, validaciones y evidencias.

El equipo consulta estos archivos antes de empezar un cambio. Cuando trabaja con agentes de IA, los usa para comunicar las decisiones vigentes y los límites del incremento. El responsable de cada cambio actualiza los documentos afectados junto con el código y el revisor comprueba que el alcance y los criterios coincidan con lo implementado. El cierre de las pruebas se registra en [VERIFICATION.md](docs/VERIFICATION.md).

[Repositorio de MediLink Móvil](https://github.com/juanpablo362/MediLink_Movil)
