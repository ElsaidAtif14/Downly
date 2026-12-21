import 'package:downly/core/storage/secure/secure_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SecureStorageService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    service = const SecureStorageService(FlutterSecureStorage());
  });

  test('reads, writes, checks, and deletes values', () async {
    expect(await service.read('test.key'), isNull);
    expect(await service.contains('test.key'), isFalse);

    await service.write('test.key', 'value');
    expect(await service.read('test.key'), 'value');
    expect(await service.contains('test.key'), isTrue);

    await service.write('test.key', 'updated');
    expect(await service.read('test.key'), 'updated');

    await service.delete('test.key');
    expect(await service.read('test.key'), isNull);
    expect(await service.contains('test.key'), isFalse);
  });

  test('reads values already present in secure storage', () async {
    FlutterSecureStorage.setMockInitialValues({'existing.key': 'secret'});
    const seededService = SecureStorageService(FlutterSecureStorage());

    expect(await seededService.read('existing.key'), 'secret');
    expect(await seededService.contains('existing.key'), isTrue);
  });
}
