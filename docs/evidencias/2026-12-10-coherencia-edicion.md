# Edición de registros y reprogramación — 10 de diciembre de 2026

Se corrigió la presentación de motivo y diagnóstico en el detalle de consultas. Se retiraron secciones de constantes y hallazgos sin campos propios en el formulario.

Los formularios conservan los datos no editados: color y observaciones de mascotas; observaciones y fecha de consultas; fecha de inicio y referencia a la consulta de tratamientos. El peso utiliza la misma conversión para validar y guardar coma o punto decimal. La reprogramación exige seleccionar un servicio vigente si el registro anterior carece de servicio o contiene uno retirado.

Validación local: `flutter test --no-pub --reporter expanded` terminó con **17 pruebas aprobadas**, código de salida 0. Siete pruebas nuevas verifican rechazo de pesos inválidos, guardado con coma y punto, conservación de datos al editar mascotas/consultas/tratamientos y selección obligatoria de servicio en las dos variantes de citas anteriores. Las pruebas usan widgets reales y un repositorio en memoria; no escriben en Supabase.

`flutter analyze --no-pub` sobre los seis archivos modificados de código y pruebas terminó sin incidencias. Los resultados detallados se guardaron localmente en `tmp/validacion-edicion-final.txt` y `tmp/analisis-edicion.txt`.

No se modificaron SQL, migraciones, tablas, columnas ni políticas de Supabase. El atributo Dart `AdminRecord.observations` representa el campo existente `consultas.observaciones` para conservar su contenido al editar otros datos.
