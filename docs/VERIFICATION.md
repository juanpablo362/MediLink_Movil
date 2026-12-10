# Entregable 7 · Informe de pruebas técnicas de MediLink Móvil

La verificación del **7 de diciembre de 2026** (hora de Hermosillo) cubrió la aplicación Flutter del paciente. Se usaron cuentas, estudios y archivos ficticios para comprobar la activación, la autenticación, los resultados, los permisos y la recuperación ante errores de comunicación. [Revisión móvil verificada `0bb7fd7`](https://github.com/juanpablo362/MediLink_Movil/commit/0bb7fd708cbc6cbb1c6565006d5934f65445fe67).

## Resultado por entorno

| Modo | Entorno y alcance | Resultado |
| --- | --- | --- |
| Flutter `debug` | Flutter 3.50.1, Dart 3.14.0 y Windows. Análisis estático, pruebas unitarias y de widgets con respuestas HTTP controladas | **Aprobado.** 42 de 42 pruebas y análisis estático sin hallazgos |
| Flutter web `release` | Compilación optimizada con una URL HTTPS de pruebas. Microsoft Edge a 430 × 850 px, con Playwright interceptando las solicitudes de la API | **Aprobado.** Compilación generada y 4 de 4 comprobaciones funcionales en navegador |
| Android `debug` y `release` | Instalación, permisos del sistema, descarga, exportación y pérdida de conectividad | **Pendiente.** El equipo no enumeró un dispositivo conectado ni un emulador configurado |
| API de MediLink, como dependencia móvil | Pruebas HTTP de servidor con SQLite local en `Debug` y con SQLite y PostgreSQL en CI en `Release` | **Aprobado.** 17 de 17 en `Debug` y ambos trabajos de CI en `Release`. La ejecución `Release` local quedó **fallida por un bloqueo del entorno**, con cero casos ejecutados |

La evidencia del servidor corresponde a la [revisión de API `7e81ede`](https://github.com/juanpablo362/MediLink/commit/7e81ede7ffff100b6464d19c17b66fca5f80ac5c) y a la [ejecución de API Release en GitHub Actions](https://github.com/juanpablo362/MediLink/actions/runs/47729645444). Las pruebas de servidor respaldan las comprobaciones de permisos y seguridad móvil que dependen de la API.

## Criterios de aceptación y resultados

| ID | Caso | Resultado esperado | Resultado obtenido | Estado y evidencia |
| --- | --- | --- | --- | --- |
| M01 | Activar una cuenta. Probar un código vencido y reutilizar uno consumido | La app envía código, usuario y contraseña. El servidor acepta una sola activación válida | Flutter web Release envió los tres campos y mostró la confirmación tras `204`. La API devolvió `410` para el código vencido y para el reutilizado | **Aprobado.** Edge B01 y API `Patient_activation_is_single_use…` |
| M02 | Iniciar sesión con contraseña correcta e incorrecta. Cerrar sesión y reutilizar el JWT | La cuenta ingresa con credenciales válidas. La API rechaza credenciales incorrectas y tokens revocados | Flutter web abrió los estudios tras `200` en login y `200` en consulta. La API devolvió `401` para la contraseña incorrecta y para el JWT después de cerrar sesión | **Aprobado.** Edge B02 y API `Patient_activation_is_single_use…` |
| M03 | Consultar estudios propios, ajenos y pendientes. Solicitar archivo y contacto | El cliente adjunta el token solo donde corresponde. La API limita resultados y archivos al paciente autorizado | Flutter envió el token a resultados de cuenta y al archivo. La consulta de contacto salió sin token. La API devolvió `404` para archivos ajenos o pendientes y `403` al paciente que intentó consultar el listado del personal | **Aprobado.** Edge B02–B03 y API `Patient_activation_is_single_use…` |
| M04 | Abrir un enlace válido, vencido o revocado. Revocar el enlace con el detalle abierto | La app muestra solo estudios autorizados y limpia la consulta al perder el acceso | La API devolvió `410` para enlaces vencidos o revocados. Flutter volvió al acceso y cerró las vistas abiertas del resultado al recibir la revocación durante una descarga | **Aprobado.** Flutter `api_pantallas_test.dart` y API `Patient_links_expire…` |
| M05 | Solicitar PDF y DICOM originales. Probar una firma inválida y un archivo fuera del límite | Conservar los bytes del PDF, mostrar píxeles del DICOM admitido y rechazar adjuntos inválidos o demasiado grandes | Edge recibió el PDF de prueba con `200` y bytes idénticos. Flutter en Debug rechazó firmas inválidas y tamaños fuera del límite, y decodificó píxeles del DICOM de prueba. La API entregó el DICOM autorizado sin transformación | **Aprobado para descarga y validación.** Edge B03, Flutter `resultados_api_test.dart` y `dicom_archivo_test.dart`. La vista previa PDF web se sigue en P04 |
| M06 | Simular desconexión y fallo de contacto. Finalizar una respuesta después de cambiar de sesión | La app informa el fallo, permite reintentar, conserva resultados válidos cuando falla el contacto y descarta respuestas tardías | Flutter mostró un error recuperable, conservó los resultados válidos sin introducir datos de demostración y descartó consultas o descargas de sesiones anteriores | **Aprobado con fallos controlados.** Flutter `resultados_api_test.dart` y `api_pantallas_test.dart` |
| M07 | Registrar una instalación para avisos. Repetir el registro, intentar como laboratorio y cerrar sesión | El registro requiere la sesión de un paciente. Repetir el envío es seguro y salir revoca la asociación | La API devolvió `204` en ambos registros y `403` al laboratorio. El emisor de pruebas recibió el aviso para la instalación prevista. Al cerrar sesión, la API devolvió `401` al repetir el registro con el token revocado | **Aprobado con emisor controlado.** API `Closing_order_notifies…`. La entrega real de Firebase se sigue en P02 |
| M08 | Abrir las cuatro pantallas a 360 px con texto ampliado y buscar un estudio | La interfaz sigue siendo utilizable y el filtro encuentra estudios con variantes de escritura | La prueba de widgets completó el recorrido a 360 px con texto ampliado. El repositorio encontró las coincidencias aun con variantes de acentos, espacios y mayúsculas | **Aprobado.** Flutter `paciente_flujos_test.dart` y `estudios_repositorio_test.dart` |

## Evidencias de ejecución

Los registros completos y las capturas acompañan la entrega local en `outputs/entregable-7/evidencias/`. Esta tabla resume las salidas verificadas.

| Archivo de evidencia local | Resultado registrado |
| --- | --- |
| `flutter-analisis.log` y `flutter-debug.log` | `No issues found!` en el análisis y `+42: All tests passed!` en la suite |
| `flutter-web-release.log` | Flutter generó `build/web` con una URL HTTPS para la integración |
| `flutter-web-release-navegador.log` | B00 mostró Acceso. B01 confirmó activación (`204`). B02 confirmó login y consulta (`200` / `200`). B03 confirmó la descarga (`200`) y la igualdad del PDF byte a byte |
| `release-00-acceso.png`, `release-01-activacion.png` y `release-02-estudios.png` | Pantalla de acceso, confirmación de alta e historial del paciente ficticio en Edge |
| `api-debug.trx` y `api-release-intento-1.log` | 17 pruebas aprobadas en Debug. El primer intento Release en Windows no pudo cargar el ensamblado de pruebas |

## Incidencias y seguimiento

| ID | Incidencia | Corrección o siguiente verificación | Estado |
| --- | --- | --- | --- |
| I01 | El primer intento de Flutter se detuvo al intentar crear `.dart-tool` en `%APPDATA%` | Se desactivó la telemetría para el proceso de pruebas con `DASH__SUPPRESS_ANALYTICS=true`. Pasaron las 42 pruebas y se generó Flutter web Release | **Cerrada** |
| I02 | El primer intento de automatización web no pudo iniciar Edge desde el entorno restringido. Los primeros localizadores tampoco reconocieron los controles de Flutter | Se ejecutó Edge en el entorno autorizado y se ajustaron los localizadores a los roles de accesibilidad. Pasaron B00 a B03 | **Cerrada** |
| I03 | El control de aplicaciones de Windows bloqueó los ensamblados Release de la API | La suite Release pasó en los trabajos Linux de CI. Queda pendiente repetirla en una instalación Windows autorizada si se requiere ese entorno | **Mitigada en CI** |
| I04 | La consulta de salud de la API alojada en Azure terminó sin respuesta HTTP por un error de resolución DNS desde el equipo de pruebas | Repetir `/health/live` y `/health/ready` desde un entorno con acceso al despliegue. Después, ejecutar el flujo móvil con una cuenta ficticia y conservar la evidencia de cliente y servidor | **Abierta.** Véase P03 |

## Pruebas pendientes

| ID | Verificación | Resultado requerido para cerrar |
| --- | --- | --- |
| P01 | Android Debug y Release en dispositivo o emulador | Instalar ambas versiones y comprobar acceso, pérdida y recuperación de conectividad, permisos y exportación de archivos |
| P02 | Firebase Cloud Messaging en Android con el entorno de pruebas habilitado | Verificar permiso concedido y denegado. Confirmar que el aviso genérico llega al dispositivo autorizado y que el cierre de sesión invalida la asociación |
| P03 | Integración de extremo a extremo contra una API accesible por HTTPS | Confirmar activación, login, consulta y descarga con datos ficticios y con los servicios de persistencia y archivos del ambiente de pruebas |
| P04 | Vista previa PDF en Flutter web Release | Renderizar la primera página de un informe ficticio y verificar que se pueda exportar. B03 cubrió la recepción y la integridad del archivo |

## Reproducción

Desde `medilinkmovil/`, con Flutter 3.50.1:

```powershell
$env:DASH__SUPPRESS_ANALYTICS = 'true'
flutter pub get
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run --dart-define=API_BASE_URL=https://localhost:5443/api/v1
```

Para repetir la comprobación de navegador, sirve `build/web`, abre Edge a 430 × 850 px y proporciona una cuenta o un código ficticio del ambiente de pruebas. Comprueba las solicitudes de activación, login, resultados y archivo en la pestaña Red. Para registrar la entrega de Firebase se requiere Android con servicios de Google Play y el proyecto Firebase de pruebas. [Configuración del cliente y de la API](INTEGRACION_API.md).

## Revalidación del 8 de diciembre de 2026

**Revisión móvil:** [d0c1bee](https://github.com/juanpablo362/MediLink_Movil/commit/d0c1bee468def2e35cee8b74afc39b4ff2e5b24e).

| Caso | Resultado esperado | Resultado obtenido | Evidencia y seguimiento |
| --- | --- | --- | --- |
| R01. Análisis estático de la revisión móvil | Completar el análisis sin hallazgos | Aprobado | `dart analyze` devolvió `No issues found!` |
| R02. Regresión de Flutter | Mantener aprobadas las pruebas de acceso, sesión, estudios, descarga y widgets | Aprobado, 42 de 42 | `flutter test --no-pub --reporter expanded` finalizó con `+42: All tests passed!` |

El informe del 7 de diciembre conserva el detalle y los resultados de su revisión original. Sus archivos históricos de evidencia se citan tal como quedaron registrados; su ubicación debe revisarse antes de adjuntarlos a la entrega.
| R03. Disponibilidad de la API de Azure | Respuesta HTTPS 200 en /health/ready | Aprobado, HTTP 200 desde el equipo de verificación | Confirma disponibilidad del servicio durante la prueba. El recorrido con cuenta ficticia sigue en P03 |
| R04. Instalar y abrir el APK de evaluación | Instalar el APK Release, abrir el acceso y navegar a la pantalla por enlace | Aprobado en Medium_Phone, API 37. ADB reportó instalación exitosa y arranque en frío. Se abrió la pantalla de acceso por enlace | Archivo y hash en la [guía de distribución](DISTRIBUCION_ANDROID.md). Capturas Android - MediLink abierto.png y Android - acceso por enlace.png en el paquete local del entregable 6 |
| R05. Distribuir el APK y verificar el acceso del evaluador | Obtener el APK por el canal aprobado y comprobar que coincide la huella | Pendiente de confirmar el canal acordado | APK y SHA256.txt preparados en el paquete local |
| R06. Conceder o denegar notificaciones con Firebase | Recibir un aviso genérico al conceder y conservar la consulta al denegar | Pendiente en Android con Firebase de pruebas | Esta compilación no habilita FCM. Véase P02 y la [guía de permisos](DISTRIBUCION_ANDROID.md) |

**Incidencia I05.** El emulador mostró un aviso de System UI sin respuesta durante la primera captura. Al elegir Wait, la pantalla de MediLink quedó disponible y se comprobó la navegación por enlace. Se conserva la captura del aviso junto con las de la repetición.

**Seguimiento de P01.** Quedó comprobada la instalación y el arranque de Release. Siguen pendientes el recorrido Android con cuenta ficticia y API real, la pérdida de conectividad, la exportación, Debug y los permisos con Firebase de pruebas.
