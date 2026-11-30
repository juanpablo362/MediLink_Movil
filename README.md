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

## Probar la aplicación

1. Pulsa **Explorar demostración**, o entra con `andrea` o `roberto` y cualquier contraseña no vacía. Otros usuarios no vacíos abren la identidad de Andrea. Es acceso simulado, sin autenticación real.
2. **Inicio** resume resultados disponibles y estudios en proceso. **Estudios** busca por nombre, folio, médico o área, sin distinguir acentos, y filtra por estado.
3. Abre un estudio disponible, consulta el **PDF de muestra** y pulsa **Guardar o compartir PDF**. El teléfono abre la hoja del sistema para guardar o compartir; el destino web descarga el archivo. La exportación no envía archivos automáticamente a un contacto.
4. Los estudios en proceso muestran seguimiento y fecha estimada; todavía no permiten consultar un informe. Con `roberto` también puedes explorar un visor ilustrativo de imágenes con zoom, corte e inversión.
5. **Avisos** permite consultar el estudio asociado y marcar avisos como leídos. **Cuenta** muestra los datos del paciente, ayuda y cierre de sesión con confirmación. Los avisos leídos y los filtros se reinician al salir.
6. **Abrir con enlace** acepta `demo-andrea`, `demo-roberto` o una URL con la ruta `/r/<código>`. Usa `demo-vencido` para ver el estado vencido; cualquier otro código muestra un enlace inválido.

El recorrido utiliza exclusivamente identidades, estudios, contactos y documentos ficticios. Las fechas de los estudios corresponden al escenario de noviembre de 2026. No se conecta a la API, no envía notificaciones FCM y no interpreta archivos DICOM. La vigencia de los enlaces es una simulación, no un mecanismo de autorización para producción. El detalle del alcance está en [docs/PROTOTIPO_FLUTTER.md](docs/PROTOTIPO_FLUTTER.md).

## Vista previa en navegador

Además de los destinos Android e iOS, se incluye web para revisar el mismo código Flutter en un navegador:

```powershell
cd medilinkmovil
flutter run -d chrome
```

La vista previa PDF en web usa PDF.js, que `printing` carga desde su CDN. Si no está disponible, la pantalla ofrece exportar el documento para abrirlo externamente.

## Pruebas

Desde `medilinkmovil/`:

```powershell
flutter analyze
flutter test
```
