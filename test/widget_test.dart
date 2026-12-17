import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:iot_mobile_app/main.dart';
import 'package:iot_mobile_app/providers/sensor_provider.dart';

class FakeSensorProvider extends SensorProvider {
  @override
  Future<void> login([
    String username = 'admin',
    String password = 'password123',
  ]) async {}

  @override
  Future<void> fetchAndSyncData() async {}

  @override
  Future<void> toggleLight() async {
    // Toggle locally without network call during widget tests
    await super.toggleLight();
  }
}

void main() {
  testWidgets('DashboardScreen renders cards, light switch, and overheat sim', (
    WidgetTester tester,
  ) async {
    final fakeProvider = FakeSensorProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<SensorProvider>.value(
        value: fakeProvider,
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('SENSOR MONITORING'), findsOneWidget);
    expect(find.text('KENDALI LAMPU'), findsOneWidget);
    expect(find.text('Lampu Mati (OFF)'), findsOneWidget);
    expect(find.text('REFRESH DARI API'), findsOneWidget);
    expect(find.text('Simulasi Overheat (S1)'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Lampu Menyala (ON)'), findsOneWidget);

    await tester.tap(find.text('Simulasi Overheat (S1)'));
    await tester.pump();
    expect(find.text('45.0'), findsOneWidget);
    expect(find.text('Reset Suhu Normal (S1)'), findsOneWidget);
  });
}
