# Prototipo móvil del paciente

> Documento histórico del recorrido de demostración. Desde el 03/12/2026, el acceso por enlace, cuenta, estudios, detalle y archivos originales están conectados con la API. La configuración y el alcance vigente están en [INTEGRACION_API.md](INTEGRACION_API.md). Los códigos `demo-*` que se describen aquí ya no se aceptan en **Abrir con enlace**.

Fecha: 30 de noviembre de 2026. Rama: `feat/prototipo`.

Este trabajo atiende la solicitud explícita de implementar el prototipo del paciente en Flutter y publicarlo en `juanpablo362/MediLink_Movil`, en la rama `feat/prototipo`. Se amplía la base móvil existente, como un prototipo independiente del incremento web INC-01 documentado anteriormente.

## Recorrido implementado

- Acceso de demostración con formulario validado, mostrar/ocultar contraseña y acceso directo para explorar.
- Entrada mediante código o URL de muestra; estados válido, vencido e inválido.
- Inicio con saludo, resumen de resultados y seguimiento de estudios pendientes.
- Historial del paciente con búsqueda por estudio, folio, médico o área y filtros por estado.
- Detalle específico del estudio seleccionado, identidad, médico, laboratorio y fecha de entrega.
- PDF de muestra generado en memoria con `pdf`, vista previa con `printing` y exportación mediante la hoja del sistema. No contiene mediciones ni diagnósticos.
- Visor ilustrativo con zoom, desplazamiento, selección de corte e inversión. No lee archivos DICOM.
- Avisos locales con estado leído y navegación al estudio asociado. No usa FCM.
- Cuenta del paciente, ayuda con preguntas frecuentes, acciones de teléfono/correo y cierre de sesión confirmado.
- Navegación inferior nativa y contenido desplazable para teléfonos y texto ampliado.

## Datos y límites

Las identidades Andrea y Roberto tienen conjuntos distintos de estudios, separados por `pacienteId`. El repositorio simulado filtra por identidad; el detalle y el generador PDF también comprueban esa relación. Estas comprobaciones hacen coherente el prototipo, pero no sustituyen autorización del servidor.

La sesión, filtros y avisos viven en memoria. No se guardan contraseñas, tokens, expedientes ni PDF de forma persistente por la app. El usuario puede guardar o compartir deliberadamente el documento ficticio a través de las acciones del sistema. Los contactos usan `example.com` y teléfonos ficticios.

La fecha estimada de entrega y los estudios pertenecen a un escenario fijo de noviembre de 2026. El acceso por enlace acepta únicamente los códigos conocidos; `demo-vencido` representa explícitamente el enlace caducado. La expiración mostrada para un código válido es informativa en este prototipo. La validación de vigencia, JWT y permisos por recurso requiere la futura API.

## Herramientas

Se conserva Flutter 3.50.1 y Dart 3.14.0, `material_ui` y la organización por funcionalidades del repositorio. Las nuevas dependencias se fijan con `pubspec.lock`:

- `pdf`: genera el documento de muestra.
- `printing`: previsualiza el PDF y abre la exportación nativa.
- `url_launcher`: abre la aplicación de teléfono o correo, con alternativa para copiar el contacto si no hay una app compatible.

Se añade el destino web exclusivamente para revisar el mismo prototipo Flutter en un navegador. Android e iOS conservan sus proyectos nativos. La compilación y firma iOS requieren macOS y el entorno Apple.

## Verificación

Desde `medilinkmovil`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```

Las pruebas cubren separación de identidades, búsqueda y filtros, enlaces inválidos/vencidos, generación de un PDF válido, denegación de PDF para pendientes/imágenes/otro paciente, navegación, cierre de sesión, reinicio de avisos y pantallas a 360 px con texto ampliado.

El flujo `Flutter prototipo` de GitHub Actions ejecuta formato, análisis, pruebas con el motor nativo en Linux y compilación de la vista previa en cada push a `feat/prototipo`. Esta comprobación permite validar el motor nativo incluso si una política de Control de aplicaciones de Windows bloquea `flutter_tester.exe` en el equipo local.

Para un teléfono Android con el entorno configurado:

```sh
flutter run
flutter build apk --debug
```

La hoja nativa para guardar/compartir debe comprobarse también en los dispositivos destino; las pruebas de widgets no envían documentos ni inician llamadas.

## Integración posterior

Conectar autenticación y enlaces con el backend HTTPS; reemplazar el repositorio simulado por las órdenes autorizadas; recuperar los PDF originales mediante la API; verificar expiración y permisos en servidor; integrar FCM y definir un visor DICOM clínico. El prototipo no decide contratos REST ni cambia el almacenamiento R2 del incremento web.
