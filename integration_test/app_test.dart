import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:birthday/main.dart';

Future<void> selectMonth(WidgetTester tester, String monthName) async {
  await tester.tap(find.byType(DropdownButtonFormField<int>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(monthName).last);
  await tester.pumpAndSettle();
}

Future<void> addBirthday(
  WidgetTester tester, {
  required String firstName,
  required String lastName,
  required String monthName,
  required String day,
  String? year,
}) async {
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextFormField).at(0), firstName);
  await tester.enterText(find.byType(TextFormField).at(1), lastName);

  await selectMonth(tester, monthName);

  await tester.enterText(find.byType(TextFormField).at(2), day);
  if (year != null) {
    await tester.enterText(find.byType(TextFormField).at(3), year);
  }

  await tester.tap(find.text('Submit'));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen displays main menu', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Birthdays'), findsOneWidget);
    expect(find.text('By Name'), findsOneWidget);
    expect(find.text('By Month/Day'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('Add a birthday and see it in By Name list', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Alice',
        lastName: 'Smith',
        monthName: 'March',
        day: '14',
        year: '1990');

    expect(find.text('Birthdays'), findsOneWidget);

    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();

    expect(find.text('Alice Smith'), findsOneWidget);
    expect(find.text('3/14/1990'), findsOneWidget);
  });

  testWidgets('Add a birthday and see it in By Month/Day list', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Bob',
        lastName: 'Jones',
        monthName: 'May',
        day: '9');

    await tester.tap(find.text('By Month/Day'));
    await tester.pumpAndSettle();

    expect(find.text('5/9'), findsOneWidget);
    expect(find.text('Bob Jones'), findsOneWidget);
  });

  testWidgets('Add multiple birthdays and verify sort order by name',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Charlie', lastName: 'Brown', monthName: 'January', day: '2');
    await addBirthday(tester,
        firstName: 'Alice', lastName: 'Zed', monthName: 'August', day: '14');
    await addBirthday(tester,
        firstName: 'Bob', lastName: 'Middle', monthName: 'May', day: '9');

    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles.length, 3);

    expect((tiles[0].title as Text).data, 'Alice Zed');
    expect((tiles[1].title as Text).data, 'Bob Middle');
    expect((tiles[2].title as Text).data, 'Charlie Brown');
  });

  testWidgets('Add multiple birthdays and verify sort order by date',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Alice', lastName: 'Zed', monthName: 'August', day: '14');
    await addBirthday(tester,
        firstName: 'Charlie', lastName: 'Brown', monthName: 'January', day: '2');
    await addBirthday(tester,
        firstName: 'Bob', lastName: 'Middle', monthName: 'May', day: '9');

    await tester.tap(find.text('By Month/Day'));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles.length, 3);

    expect((tiles[0].title as Text).data, '1/2');
    expect((tiles[1].title as Text).data, '5/9');
    expect((tiles[2].title as Text).data, '8/14');
  });

  testWidgets('Edit a birthday', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Alice', lastName: 'Smith', monthName: 'March', day: '15');

    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    expect(find.text('Edit Birthday'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Alicia');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Alicia Smith'), findsOneWidget);
    expect(find.text('Alice Smith'), findsNothing);
  });

  testWidgets('Delete a birthday', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Bob', lastName: 'Jones', monthName: 'July', day: '4');

    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();
    expect(find.text('Bob Jones'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    expect(find.text('Remove Bob Jones?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Bob Jones'), findsNothing);
    expect(find.text('No birthdays yet. Add one!'), findsOneWidget);
  });

  testWidgets('Form validation rejects empty fields', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsNWidgets(4));
  });

  testWidgets('Form validation rejects invalid day', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Test');
    await tester.enterText(find.byType(TextFormField).at(1), 'User');

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('January').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(2), '32');

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Enter 1-31'), findsOneWidget);
  });

  testWidgets('Cancel delete keeps birthday', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addBirthday(tester,
        firstName: 'Keep', lastName: 'Me', monthName: 'June', day: '1');

    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Keep Me'), findsOneWidget);
  });
}
