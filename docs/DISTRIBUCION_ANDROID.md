# Distribución Android y permisos de MediLink Móvil

## Artefacto de evaluación

El destino de esta guía es Android 7 (API 24) o posterior. Para comprobar el permiso de notificaciones se necesita Android 13 (API 33) o posterior. Usa un dispositivo o emulador con servicios de Google Play para validar Firebase Cloud Messaging (FCM).

La configuración actual de Gradle genera una compilación release con firma de depuración. Este APK es apto para evaluación directa. La modalidad de entrega debe confirmarse con el equipo antes de publicar o compartir el artefacto. Si la modalidad acordada es Google Play, se requiere un AAB con identificador y firma de publicación configurados para la aplicación en Play Console.

Desde la carpeta medilinkmovil del repositorio, con Flutter y el Android SDK configurados:

```powershell
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://servidor-de-evaluacion/api/v1
Get-FileHash build/app/outputs/flutter-apk/app-release.apk -Algorithm SHA256
```

Sustituye la URL por la de la API HTTPS de evaluación. Guarda con el artefacto la revisión de Git, versión, nombre del archivo y huella SHA-256. Entrega el archivo por el canal acordado y comprueba que el evaluador pueda abrirlo. Conserva el enlace o comprobante de acceso con la misma huella, sin datos clínicos ni credenciales.

### APK generado el 8 de diciembre de 2026

- Archivo de evaluación: **MediLink-Movil-0.1.0-android.apk**, versión 0.1.0+1, revisión de código d0c1bee.
- SHA-256: `b26261b76464f52ac5f8cc633921770e9c20f36436b3c1e68f10667ad03244c0`.
- API configurada: https://app-medilnik-api-b0cnbubghyhbb5e4.mexicocentral-01.azurewebsites.net/api/v1.
- Instalación y arranque: comprobados en el emulador Medium_Phone, Android API 37, con capturas en el paquete local del entregable 6.
- Modalidad externa y acceso del evaluador: pendientes de confirmación. Esta compilación se generó sin configuración FCM de evaluación.

## Instalar y abrir

1. Copia el APK al dispositivo, o descárgalo por el canal de evaluación. Verifica su huella antes de instalarlo.
2. Abre el archivo y elige **Instalar**. Si Android lo solicita, permite temporalmente la instalación desde la aplicación que abrió el archivo y revoca ese permiso cuando termines. En un dispositivo de pruebas con depuración USB también puedes ejecutar:

   ```powershell
   adb devices -l
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

3. Abre **MediLink** y verifica que aparezca la pantalla de acceso. Usa una cuenta ficticia o un enlace vigente de evaluación para consultar un estudio.
4. Si Android informa que la firma de la aplicación instalada es distinta, usa un dispositivo de evaluación limpio. Desinstalar una versión previa elimina sus datos locales.

## Permisos

- **Internet (android.permission.INTERNET).** Declarado en android/app/src/main/AndroidManifest.xml. Permite autenticar, consultar resultados, descargar documentos y comunicarse con Firebase. Android lo concede al instalar. Si se bloquea la red o el servicio HTTPS es inaccesible, la consulta real informa el problema y permite reintentar.
- **Notificaciones (android.permission.POST_NOTIFICATIONS).** Declarado en el mismo manifiesto y solicitado en tiempo de ejecución en Android 13 o posterior al habilitar avisos. Con autorización, la app puede vincular esta instalación de una cuenta real al servicio de avisos. Si se deniega, el registro devuelve un resultado vacío, y el paciente conserva el acceso a sus estudios. El usuario puede revisar la autorización en **Ajustes > Aplicaciones > MediLink > Notificaciones**.
- **Archivos.** Guardar o compartir el PDF/DICOM requiere una acción del usuario y usa la interfaz del sistema. La aplicación no solicita acceso general al almacenamiento. Si se cancela la operación, el paciente puede seguir consultando el estudio.
- **Instalación de aplicaciones desconocidas.** Puede solicitarla el sistema para el navegador o gestor de archivos que abre el APK. Es un permiso del instalador utilizado para la distribución directa.

Para probar avisos reales, configura el proyecto Firebase de pruebas y la API correspondiente siguiendo [la integración](INTEGRACION_API.md). Usa estudios ficticios y comprueba las dos opciones de permiso.

## Evidencia requerida

Registra el resultado de la instalación y apertura con versión de Android y huella del artefacto. Registra también el resultado del acceso con Internet bloqueado y de las notificaciones concedidas o denegadas. El [informe de verificación](VERIFICATION.md) contiene los resultados y las incidencias. La compilación, la instalación y la difusión a evaluadores se comprueban por separado.
