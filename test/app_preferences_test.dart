import 'package:downly/core/storage/preferences/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  late AppPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    preferences = AppPreferences(sharedPreferences);
  });

  test('reads and writes each supported preference type', () async {
    expect(preferences.getBool('bool'), isNull);
    expect(preferences.getInt('int'), isNull);
    expect(preferences.getDouble('double'), isNull);
    expect(preferences.getString('string'), isNull);
    expect(preferences.getStringList('stringList'), isNull);

    expect(await preferences.setBool('bool', true), isTrue);
    expect(await preferences.setInt('int', 7), isTrue);
    expect(await preferences.setDouble('double', 2.5), isTrue);
    expect(await preferences.setString('string', 'value'), isTrue);
    expect(
      await preferences.setStringList('stringList', ['one', 'two']),
      isTrue,
    );

    expect(preferences.getBool('bool'), isTrue);
    expect(preferences.getInt('int'), 7);
    expect(preferences.getDouble('double'), 2.5);
    expect(preferences.getString('string'), 'value');
    expect(preferences.getStringList('stringList'), ['one', 'two']);

    expect(sharedPreferences.getBool('bool'), isTrue);
    expect(sharedPreferences.getString('string'), 'value');
  });

  test('contains and remove operate on stored keys', () async {
    expect(preferences.contains('string'), isFalse);

    await preferences.setString('string', 'value');
    expect(preferences.contains('string'), isTrue);

    expect(await preferences.remove('string'), isTrue);
    expect(preferences.contains('string'), isFalse);
    expect(preferences.getString('string'), isNull);
  });
}
