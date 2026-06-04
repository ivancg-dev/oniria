import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oniria_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  testWidgets('navigates from splash to login without a session', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OniriaApp());

    expect(find.text('ONIRIA'), findsOneWidget);
    expect(find.text('Where words dream'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
