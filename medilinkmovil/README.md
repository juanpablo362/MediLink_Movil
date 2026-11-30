# medilinkmovil

App Flutter del paciente. La guía de entorno, ejecución y el enlace al repositorio están en el [README de la raíz](../README.md). El reporte de versiones está en [docs/REPORTE_HERRAMIENTAS.md](../docs/REPORTE_HERRAMIENTAS.md).

Desde esta carpeta:

```powershell
flutter pub get
flutter run
```

Pulsa **Explorar demostración** para recorrer el prototipo como Andrea. También puedes usar los usuarios `andrea` o `roberto` con cualquier contraseña no vacía, o los enlaces `demo-andrea` / `demo-roberto`.

Incluye Inicio, Estudios con búsqueda y filtros, detalle y seguimiento, vista previa y exportación de PDF de muestra, visor ilustrativo de imágenes, Avisos, Cuenta y Ayuda. Los datos y los documentos son ficticios; la autenticación, la API, FCM y un visor DICOM clínico quedan pendientes de integración.

```powershell
flutter analyze
flutter test
```
