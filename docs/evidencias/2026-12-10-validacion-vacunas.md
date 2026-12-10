# Validación local del formulario de vacunas — 10 de diciembre de 2026

Se corrigió el estado inicial de una vacuna nueva a `Pendiente`. Al editar se conserva un estado admitido (`Pendiente`, `Aplicada`, `Completa` o `Vencida`); si el valor anterior no pertenece a esa lista, se propone `Pendiente` solo en el formulario. No se actualiza ningún registro al abrir o cancelar. El selector de mascota admite nombres largos dentro del ancho del diálogo.

Comprobaciones ejecutadas:

- `flutter test --no-pub`: 10 pruebas aprobadas, salida 0.
- Tres regresiones nuevas en `test/vaccine_form_test.dart`: apertura y guardado de vacuna nueva con Pendiente; conservación del estado válido Completa al editar; propuesta de Pendiente para un valor antiguo Activo sin alterar ese registro al cancelar.
- `flutter analyze --no-pub lib/models/admin/screens/admin_crud_screens.dart test/vaccine_form_test.dart`: sin incidencias, salida 0.
- `flutter build web --no-pub --output tmp/web-validacion-vacunas`: compilación web JavaScript terminada, salida 0. El diagnóstico opcional de Wasm informó incompatibilidades de `flutter_secure_storage_web`; también hubo un aviso de fuentes Cupertino. No impidieron la compilación web solicitada.

Las regresiones usan widgets reales y el repositorio DEMO en memoria. No son pruebas de producción contra Supabase ni modifican la base de datos. El resultado temporal de compilación no se publicó ni reemplaza una release.
