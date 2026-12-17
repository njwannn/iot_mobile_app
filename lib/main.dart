// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sensor_provider.dart';
import 'shared/theme.dart';
import 'widgets/control_card.dart';
import 'widgets/status_card.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => SensorProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isOverheated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<SensorProvider>();
      await provider.login();
      await provider.fetchAndSyncData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensorProvider = context.watch<SensorProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SENSOR MONITORING'),
        actions: [
          IconButton(
            tooltip: 'Login Ulang JWT',
            onPressed: () async {
              final provider = context.read<SensorProvider>();
              await provider.login();
              await provider.fetchAndSyncData();
            },
            icon: Icon(
              sensorProvider.isAuthenticated ? Icons.lock_open : Icons.lock,
              color: sensorProvider.isAuthenticated
                  ? AppColors.primary
                  : AppColors.danger,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (sensorProvider.isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(),
            ),
          if (sensorProvider.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                sensorProvider.errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ControlCard(
            isOn: sensorProvider.isLightOn,
            brightness: sensorProvider.brightness,
            onToggle: (_) {
              context.read<SensorProvider>().toggleLight();
            },
          ),
          const SizedBox(height: 16),
          ...sensorProvider.sensors.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: StatusCard(
                label: s.name,
                value: s.value,
                unit: s.unit,
                status: s.state,
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: sensorProvider.sensors.isEmpty
                ? null
                : () {
                    final targetId = sensorProvider.sensors.first.id;
                    setState(() {
                      _isOverheated = !_isOverheated;
                    });
                    context.read<SensorProvider>().updateTemperature(
                          targetId,
                          _isOverheated ? 45.0 : 28.5,
                        );
                  },
            icon: const Icon(Icons.thermostat),
            label: Text(
              _isOverheated ? 'Reset Suhu Normal (S1)' : 'Simulasi Overheat (S1)',
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: sensorProvider.isLoading
                ? null
                : () {
                    context.read<SensorProvider>().fetchAndSyncData();
                  },
            icon: const Icon(Icons.refresh),
            label: const Text('REFRESH DARI API'),
          ),
        ],
      ),
    );
  }
}
