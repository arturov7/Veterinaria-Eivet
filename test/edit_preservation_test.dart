import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:proyecto_final_360/models/admin/admin_models.dart';
import 'package:proyecto_final_360/models/admin/admin_repository.dart';
import 'package:proyecto_final_360/models/admin/controllers/admin_controller.dart';
import 'package:proyecto_final_360/models/admin/screens/admin_crud_screens.dart';
import 'package:proyecto_final_360/models/admin/utils/admin_validators.dart';
import 'package:proyecto_final_360/models/admin/utils/admin_theme.dart';
import 'package:proyecto_final_360/models/movil/appointment_request.dart';
import 'package:proyecto_final_360/models/movil/registro.dart';
import 'package:proyecto_final_360/repositories/movil/veterinary_catalog_repository.dart';
import 'package:proyecto_final_360/screens/movil/appointment_form_screen.dart';

Future<DemoAdminRepository> openEditor(WidgetTester tester, String type) async {
  tester.view.physicalSize = const Size(2000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final repository = DemoAdminRepository();
  await repository.saveOwner(const Owner(name: 'Titular QA'));
  final owner = (await repository.owners()).single;
  await repository.savePet(
    AdminPet(
      ownerId: owner.id!,
      name: 'Mora',
      color: 'Negro',
      notes: 'Observación original',
      weight: 20,
    ),
  );
  final pet = (await repository.pets()).single;
  if (type != 'pets') {
    await repository.saveRecord(
      type,
      AdminRecord(
        petId: pet.id!,
        title: 'Motivo original',
        detail: 'Diagnóstico original',
        observations: 'Observaciones conservadas',
        relatedId: 'consulta-qa',
        date: DateTime(2026, 10, 24),
        status: type == 'tratamientos' ? 'Activo' : '',
      ),
    );
  }
  final owners = OwnersController(repository);
  final pets = PetsController(repository);
  final records = AdminController<AdminRecord>(repository, type);
  await owners.load();
  await pets.load();
  if (type != 'pets') await records.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: owners),
        ChangeNotifierProvider.value(value: pets),
        ChangeNotifierProvider.value(value: records),
      ],
      child: MaterialApp(
      theme: AdminTheme.light(),
        home: Scaffold(
          body: type == 'pets'
              ? const PetsScreen()
              : Consumer<AdminController<AdminRecord>>(
                  builder: (_, c, _) =>
                      RecordsScreen(title: type, type: type, controller: c),
                ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Finder field(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
);

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar'));
  await tester.tap(find.text('Guardar'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  test('Peso rechaza letras, cero y valores no finitos', () {
    for (final invalid in ['abc', '25 kg', '0', '-1', 'NaN', 'Infinity']) {
      expect(AdminValidators.positiveDecimal(invalid), isNotNull);
    }
  });

  for (final value in ['23,5', '23.5']) {
    testWidgets('Editar mascota guarda $value y conserva datos no editados', (
      tester,
    ) async {
      final repository = await openEditor(tester, 'pets');
      final before = (await repository.pets()).single;
      await tester.ensureVisible(find.text('Editar ficha'));
      await tester.tap(find.text('Editar ficha'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Peso (kg)'), value);
      await save(tester);
      final after = (await repository.pets()).single;
      expect(after.id, before.id);
      expect(after.weight, 23.5);
      expect(after.color, 'Negro');
      expect(after.notes, 'Observación original');
    });
  }

  for (final type in ['consultas', 'tratamientos']) {
    testWidgets('Editar $type conserva fecha y datos ajenos al formulario', (
      tester,
    ) async {
      final repository = await openEditor(tester, type);
      final before = (await repository.records(type)).single;
      if (type == 'consultas') {
        // El diagnóstico debe aparecer bajo su propio encabezado en el detalle.
        expect(
          tester.getTopLeft(find.text('Diagnóstico original').last).dy,
          greaterThan(tester.getTopLeft(find.text('Diagnóstico')).dy),
        );
        await tester.ensureVisible(find.byIcon(Icons.save_outlined));
        await tester.tap(find.byIcon(Icons.save_outlined));
      } else {
        await tester.tap(find.byTooltip('Editar'));
      }
      await tester.pumpAndSettle();
      await tester.enterText(
        field(type == 'consultas' ? 'Motivo' : 'Nombre'),
        'Texto modificado',
      );
      await save(tester);
      final after = (await repository.records(type)).single;
      expect(after.id, before.id);
      expect(after.title, 'Texto modificado');
      expect(after.date, DateTime(2026, 10, 24));
      expect(after.relatedId, 'consulta-qa');
      expect(
        after.toMap('consultas')['observaciones'],
        'Observaciones conservadas',
      );
      expect(after.detail, 'Diagnóstico original');
    });
  }

  for (final reason in [
    'Solo motivo anterior',
    'Servicio: Guardería\nMotivo: Prueba anterior',
  ]) {
    testWidgets('Reprogramación exige elegir servicio vigente: $reason', (
      tester,
    ) async {
      await tester.pumpWidget(
        Provider(
          create: (_) => VeterinaryCatalogRepository(),
          child: MaterialApp(
            home: AppointmentFormScreen(
              pets: const [Registro(id: 'mascota-qa', titulo: 'Mora')],
              initial: AppointmentRequest(
                id: 'cita-qa',
                petId: 'mascota-qa',
                petName: 'Mora',
                scheduledAt: DateTime.now().add(const Duration(days: 1)),
                reason: reason,
                status: 'Pendiente',
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Selecciona el servicio veterinario.'), findsOneWidget);
      expect(find.text('¿Qué servicio necesita?'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.text('Vacunación')))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vacunación'));
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Elige fecha y hora'), findsOneWidget);
    });
  }
}
