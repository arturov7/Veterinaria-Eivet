import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:proyecto_final_360/models/admin/admin_models.dart';
import 'package:proyecto_final_360/models/admin/admin_repository.dart';
import 'package:proyecto_final_360/models/admin/controllers/admin_controller.dart';
import 'package:proyecto_final_360/models/admin/screens/admin_crud_screens.dart';

Future<DemoAdminRepository> openVaccines(
  WidgetTester tester, {
  String? existingStatus,
}) async {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final repository = DemoAdminRepository();
  await repository.saveOwner(const Owner(name: 'Propietario de prueba'));
  final owner = (await repository.owners()).single;
  await repository.savePet(AdminPet(ownerId: owner.id!, name: 'Mascota QA'));
  final pet = (await repository.pets()).single;
  if (existingStatus != null) {
    await repository.saveRecord(
      'vacunas',
      AdminRecord(petId: pet.id!, title: 'Vacuna QA', status: existingStatus),
    );
  }
  final owners = OwnersController(repository);
  final pets = PetsController(repository);
  final vaccines = VaccinesController(repository);
  await Future.wait([owners.load(), pets.load(), vaccines.load()]);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: owners),
        ChangeNotifierProvider.value(value: pets),
        ChangeNotifierProvider.value(value: vaccines),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Consumer<VaccinesController>(
            builder: (_, controller, _) => RecordsScreen(
              title: 'Vacunas',
              type: 'vacunas',
              controller: controller,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Finder get vaccineStatusField => find.byWidgetPredicate(
  (widget) =>
      widget is DropdownButtonFormField<String> &&
      widget.decoration.labelText == 'Estado de la vacuna',
);

void main() {
  testWidgets('Nueva vacuna abre y guarda con estado Pendiente', (
    tester,
  ) async {
    final repository = await openVaccines(tester);
    await tester.tap(find.text('Nuevo registro'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(vaccineStatusField)
          .initialValue,
      'Pendiente',
    );
    final name = find
        .descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.enterText(name, 'Vacuna de prueba');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final saved = (await repository.records('vacunas')).single;
    expect(saved.title, 'Vacuna de prueba');
    expect(saved.status, 'Pendiente');
  });

  testWidgets('Editar vacuna conserva un estado válido', (tester) async {
    await openVaccines(tester, existingStatus: 'Completa');
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(vaccineStatusField)
          .initialValue,
      'Completa',
    );
  });

  testWidgets('Estado antiguo inválido se corrige solo en el formulario', (
    tester,
  ) async {
    final repository = await openVaccines(tester, existingStatus: 'Activo');
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(vaccineStatusField)
          .initialValue,
      'Pendiente',
    );
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect((await repository.records('vacunas')).single.status, 'Activo');
  });
}
