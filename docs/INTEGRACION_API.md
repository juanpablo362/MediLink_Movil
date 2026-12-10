# Integración del paciente con la API

Integración iniciada el 3 de diciembre de 2026. Alcance actual en develop.

Se conectan las pantallas de enlace, cuenta, estudios, detalle, PDF e imagen al contrato existente de `MediLink.Api`. Esta integración es de consulta: no cambia la API ni el flujo del personal del laboratorio.

## Configuración y ejecución

Desde `medilinkmovil/`, con Flutter 3.50.1:

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=https://tu-servidor/api/v1
```

`API_BASE_URL` es configuración pública de compilación, no una credencial. Incluye el prefijo `/api/v1`, sin token ni parámetros. Las compilaciones release requieren HTTPS. Sin definición, debug usa `http://10.0.2.2:5080/api/v1` en Android y `http://127.0.0.1:5080/api/v1` en los demás destinos. Confirma el puerto de tu API antes de ejecutar. La demostración no necesita servidor.

### Android local

Con la API escuchando en el equipo en el puerto 5080:

```powershell
flutter run -d <id-emulador> --dart-define=API_BASE_URL=http://10.0.2.2:5080/api/v1
```

Para un teléfono conectado por USB, puedes reenviar el puerto y utilizar loopback:

```powershell
adb reverse tcp:5080 tcp:5080
flutter run -d <id-telefono> --dart-define=API_BASE_URL=http://127.0.0.1:5080/api/v1
```

El permiso de Internet está en el manifiesto principal. La excepción HTTP de debug se limita a `localhost`, `127.0.0.1` y `10.0.2.2`. Para otros equipos o una compilación release, utiliza HTTPS con certificado válido. No se han relajado las políticas de transporte de iOS.

### Navegador

```powershell
flutter run -d chrome --web-port 4270 --dart-define=API_BASE_URL=http://127.0.0.1:5080/api/v1
```

La API debe incluir el origen exacto que muestre Chrome en `Cors:Origins`, por ejemplo `http://localhost:4270` o `http://127.0.0.1:4270`. Conserva también los orígenes de la aplicación web existente. Al ejecutar la API desde PowerShell se pueden agregar mediante variables de entorno:

```powershell
$env:Cors__Origins__1='http://localhost:4270'
$env:Cors__Origins__2='http://127.0.0.1:4270'
```

CORS solo afecta al destino web. PDF.js, utilizado por `printing` para la vista previa web, se carga desde su CDN; si no está disponible, se puede guardar el PDF original.

## Acceso y contrato

El paciente puede abrir un enlace emitido por el laboratorio o activar e iniciar sesión con su cuenta. La demostración usa identidades ficticias y funciona sin la API.

| Pantalla | Operación bajo `/api/v1` | Datos utilizados |
|---|---|---|
| Activación y acceso por cuenta | `POST /cuentas-paciente/activar` y `POST /auth/login` con tipo paciente | Código de activación, usuario, contraseña y sesión JWT |
| Estudios y archivos de cuenta | `GET /resultados/cuenta` y `GET /resultados/cuenta/archivos/{adjuntoId}` | Resultados autorizados con JWT y estudios pendientes en la consulta de cuenta |
| Avisos | `PUT /cuentas-paciente/dispositivo-push` | Identificador FCM de la instalación autorizada |
| Enlace | `GET /resultados/{token}` | Nombre, vencimiento y órdenes autorizadas |
| Cuenta y ayuda | `GET /resultados/contacto` y respuesta del enlace | Nombre del paciente, vigencia y contacto del laboratorio |
| Estudios y detalle | Respuesta de `GET /resultados/{token}` | Folio, fecha de entrega, clave/nombre del estudio y adjuntos |
| PDF e imagen | `GET /resultados/{token}/archivos/{adjuntoId}` | Bytes originales del adjunto autorizado |

El laboratorio genera el enlace desde su flujo existente, con resultados adjuntos y la orden cerrada. La app acepta el token de 43 caracteres base64url, la URL `/r/<token>`, `/#/r/<token>` y la URL de consulta `/api/v1/resultados/<token>`. El origen del enlace pegado no cambia el servidor configurado: solo se extrae el token. No se siguen redirecciones de descarga.

El contrato devuelve únicamente órdenes cerradas dentro del alcance del enlace, que puede limitarse a una orden. No es un expediente completo ni una lista de estudios pendientes. No entrega ID público del paciente, fecha de nacimiento, correo o teléfono del paciente, médico ni fecha de registro; la interfaz omite esos campos. La cuenta es de consulta, sin edición de perfil. En una sesión real de paciente, los avisos dependen de Firebase y del permiso del dispositivo.

## Firebase para Android

Para probar avisos reales, el responsable de Firebase verifica que el identificador de paquete y las opciones Android de lib/firebase_options.dart correspondan al proyecto de evaluación que usa la API. Compila con la configuración del cliente de pruebas mediante --dart-define=FIREBASE_API_KEY o un archivo local pasado a --dart-define-from-file. Usa firebase-secrets.example.json como referencia y conserva el archivo local fuera de Git. La credencial del servidor de Firebase se configura solo en la API. Si el cliente se compila sin configuración de Firebase, permite verificar el resto de la aplicación. Consulta la [guía de permisos](DISTRIBUCION_ANDROID.md).

## Sesión y errores

El token y los resultados viven en memoria. Al salir se limpia la sesión y la navegación. La app no implementa caché persistente de expedientes ni de credenciales y no imprime tokens ni respuestas clínicas. Guardar o compartir un archivo requiere pulsar la acción correspondiente; el plugin del sistema puede crear archivos temporales para compartirlo.

La API mantiene la autorización por recurso. La app atiende los estados 401/403/404/410, elimina el acceso actual cuando se deniega una descarga o actualización y cancela resultados de solicitudes anteriores. Un temporizador cierra la consulta al vencer el enlace. Las fallas de red, 429 y errores del servidor permiten reintentar sin cargar datos de demostración. Si falla una actualización, se conserva la última consulta con un mensaje visible. El fallo del contacto no impide abrir los resultados válidos.

La descarga verifica la firma PDF o DICOM y limita cada archivo a **64 MiB** en el cliente, incluso si el servidor permite archivos mayores. Hay límites adicionales de tiempo y tamaño para las respuestas. Solicita al laboratorio los archivos que excedan ese límite.

## PDF e imagen original

El PDF usa los bytes devueltos por la API; no se sustituye por el informe generado de demostración. Se pueden seleccionar varios adjuntos de un estudio.

La pantalla de imagen interpreta DICOM Part 10, little endian sin compresión, VR implícito o explícito, MONOCHROME1/2, 8 o 16 bits con o sin signo. Aplica bits almacenados, pendiente/intercepto y ventana LINEAR. Si no hay ventana, ajusta el rango al mínimo/máximo del corte. Permite zoom, desplazamiento, inversión y selección de frame. Límite: 16 millones de píxeles por frame y 512 frames.

Los archivos comprimidos, de color, big endian o con transformaciones avanzadas muestran un mensaje de incompatibilidad y permiten guardar el DICOM original dentro del límite de descarga. La vista es básica de consulta; no sustituye un visor diagnóstico y no modifica el archivo original. No hay endpoint de miniaturas en la API actual. Referencias utilizadas: [estructura DICOM PS3.5](https://dicom.nema.org/medical/dicom/current/output/chtml/part05/chapter_7.html) y [ventana DICOM PS3.3 C.11.2](https://dicom.nema.org/medical/dicom/current/output/chtml/part03/sect_C.11.2.html).

## Verificación

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
flutter build web --release --dart-define=API_BASE_URL=https://tu-servidor/api/v1
```

Las pruebas cubren contrato, enlaces inválidos/vencidos, errores de red/servidor, aislamiento entre consultas, revocación con detalle abierto, navegación, descarga original y decodificación de píxeles DICOM. GitHub Actions ejecuta las pruebas nativas en Linux.

También se incluye una comprobación opcional de lectura contra una API real de pruebas. No crea ni modifica recursos y no imprime el enlace ni la identidad:

```powershell
$env:MEDILINK_TEST_API='http://127.0.0.1:5080/api/v1'
$env:MEDILINK_TEST_ENLACE='<enlace-personal-de-prueba>'
dart run tool/verificar_api.dart
```

Se comprobó el cliente contra una instancia aislada de la API existente, con una orden cerrada ficticia que incluía un PDF y un DICOM sin compresión. La comprobación resolvió el enlace, descargó ambos originales y generó una imagen a partir de los píxeles DICOM.
