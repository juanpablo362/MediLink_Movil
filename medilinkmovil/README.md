# medilinkmovil

App Flutter del paciente. La guía de entorno, ejecución y el enlace al repositorio están en el [README de la raíz](../README.md). El reporte de versiones está en [docs/REPORTE_HERRAMIENTAS.md](../docs/REPORTE_HERRAMIENTAS.md).

Desde esta carpeta:

```powershell
flutter pub get
flutter run
```

Para consultar datos reales~~~~, configura la API y pega el enlace personal del laboratorio en **Abrir con enlace**:

```powershell
flutter run --dart-define=API_BASE_URL=https://tu-servidor/api/v1
```

Incluye cuenta con nombre y vigencia, estudios liberados, detalle, PDF original e imagen DICOM sin compresión compatible. El acceso del paciente usa el enlace, sin el login del personal del laboratorio. Consulta [INTEGRACION_API.md](../docs/INTEGRACION_API.md) para emulador, navegador, contrato y límites.

**Explorar demostración** conserva el recorrido ficticio de Andrea; el formulario de demostración también admite `roberto` y cualquier contraseña no vacía. No se ha integrado FCM.

```powershell
flutter analyze
flutter test
```
