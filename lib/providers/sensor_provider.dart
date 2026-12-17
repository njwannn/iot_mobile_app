// lib/providers/sensor_provider.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class Sensor {
  final String id;
  final String name;
  double value;
  final String unit;
  String state; // OK, WARNING, DANGER

  Sensor({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.state,
  });

  factory Sensor.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '-';
    final rawState = json['st']?.toString() ?? 'UNKNOWN';
    return Sensor(
      id: id,
      name: json['name']?.toString() ?? id,
      value: (json['v'] as num?)?.toDouble() ?? 0,
      unit: json['u']?.toString() ?? '',
      state: rawState == 'WARN' ? 'WARNING' : rawState,
    );
  }
}

class SensorProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Data sensor tiruan awal (digunakan sebelum fetch API atau saat simulasi lokal)
  List<Sensor> _sensors = [
    Sensor(id: 'S1', name: 'DHT22-V2', value: 28.5, unit: '°C', state: 'OK'),
    Sensor(id: 'S2', name: 'Ambient Temp', value: 24.5, unit: '°C', state: 'OK'),
  ];

  bool _isLightOn = false;
  int _brightness = 0;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  List<Sensor> get sensors => _sensors;
  bool get isLightOn => _isLightOn;
  int get brightness => _brightness;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  void updateTemperature(String id, double value) {
    final index = _sensors.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sensors[index].value = value;
      if (value >= 15 && value <= 35) {
        _sensors[index].state = 'OK';
      } else if (value > 35 && value <= 40) {
        _sensors[index].state = 'WARNING';
      } else {
        _sensors[index].state = 'DANGER';
      }
      notifyListeners();
    }
  }

  void setBrightness(int value) {
    _brightness = value.clamp(0, 100);
    _isLightOn = _brightness > 0;
    notifyListeners();
  }

  Future<void> toggleLight() async {
    _isLightOn = !_isLightOn;
    _brightness = _isLightOn ? 80 : 0;
    notifyListeners();

    try {
      final result = await _apiService.toggleLight();
      _isLightOn = result['isOn'] == true || result['status'] == 'ON';
      _brightness = (result['brightness'] as num?)?.toInt() ??
          (_isLightOn ? 80 : 0);
      notifyListeners();
    } catch (_) {
      // Pertahankan perubahan reaktif lokal jika server belum terhubung
    }
  }

  Future<void> login([
    String username = 'admin',
    String password = 'password123',
  ]) async {
    _errorMessage = null;
    try {
      await _apiService.login(username, password);
      _isAuthenticated = true;
      notifyListeners();
    } catch (error) {
      _isAuthenticated = false;
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<void> fetchAndSyncData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _apiService.fetchMobileDashboard();
      _sensors = data.map(Sensor.fromJson).toList();

      final lightData = await _apiService.fetchLightStatus();
      _isLightOn = lightData['status'] == 'ON' || lightData['isOn'] == true;
      _brightness = (lightData['brightness'] as num?)?.toInt() ??
          (_isLightOn ? 80 : 0);
      _isAuthenticated = true;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
