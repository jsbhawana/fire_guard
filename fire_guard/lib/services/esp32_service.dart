import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class ESP32Service {
  String _ipAddress = '';
  bool _isSimulationMode = true;
  final Random _random = Random();

  // Baseline values for simulation
  double _simTemp = 25.4;
  double _simHum = 44.0;
  int _simSmoke = 53;
  bool _simFlame = false;

  String get ipAddress => _ipAddress;
  bool get isSimulationMode => _isSimulationMode;

  set ipAddress(String ip) {
    _ipAddress = ip.trim();
    if (_ipAddress.isNotEmpty) {
      _isSimulationMode = false;
    } else {
      _isSimulationMode = true;
    }
  }

  set isSimulationMode(bool value) {
    _isSimulationMode = value;
  }

  /// Sets simulation baselines directly (useful for simulating fire/warning states)
  void setSimulationBaselines({
    required double temperature,
    required double humidity,
    required int smoke,
    required bool flame,
  }) {
    _simTemp = temperature;
    _simHum = humidity;
    _simSmoke = smoke;
    _simFlame = flame;
  }

  /// Fetches sensor readings either from the ESP32 web server or simulation.
  Future<Map<String, dynamic>> fetchSensorData() async {
    if (_isSimulationMode || _ipAddress.isEmpty) {
      // Simulate slight realistic fluctuations
      _simTemp += (_random.nextDouble() - 0.5) * 0.4;
      _simHum += (_random.nextDouble() - 0.5) * 0.6;
      _simSmoke += _random.nextInt(3) - 1;

      // Keep sensor values bounded in simulation
      _simTemp = _simTemp.clamp(15.0, 100.0);
      _simHum = _simHum.clamp(10.0, 100.0);
      _simSmoke = _simSmoke.clamp(0, 1000);

      // Return simulated readings
      return {
        'temperature': double.parse(_simTemp.toStringAsFixed(1)),
        'humidity': double.parse(_simHum.toStringAsFixed(1)),
        'smoke': _simSmoke,
        'flame': _simFlame,
      };
    }

    // Hardware mode: fetch real values from ESP32 web server
    final url = Uri.parse('http://$_ipAddress/status');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Expecting keys: temp, hum, smoke, flame
        return {
          'temperature': double.parse(
            (data['temp'] ?? data['temperature'] ?? 0.0).toString(),
          ),
          'humidity': double.parse(
            (data['hum'] ?? data['humidity'] ?? 0.0).toString(),
          ),
          'smoke': int.parse((data['smoke'] ?? 0).toString()),
          'flame': data['flame'] == true || data['flame'] == 1,
        };
      } else {
        throw Exception('Server returned status: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback to simulation on network error and throw exception for UI notification
      _isSimulationMode = true;
      rethrow;
    }
  }

  /// Triggers the water dispenser (relay) connected to the ESP32.
  Future<bool> triggerDispenser(bool turnOn) async {
    if (_isSimulationMode || _ipAddress.isEmpty) {
      // Simulation: immediately return success
      return true;
    }

    // Hardware mode: trigger ESP32 relay endpoint
    final stateParam = turnOn ? '1' : '0';
    final url = Uri.parse('http://$_ipAddress/dispense?state=$stateParam');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
