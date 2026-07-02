import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/esp32_service.dart';
import '../services/notification_service.dart';

class FireGuardController extends ChangeNotifier {
  final ESP32Service _esp32Service = ESP32Service();
  final NotificationService _notificationService = NotificationService();

  // Settings & Thresholds (Defaults from mockup)
  double _tempAlarm = 60.0;
  double _tempWarn = 45.0;
  int _smokeAlarm = 200;
  int _smokeWarn = 100;

  // Theme & Profile preferences
  bool _isDarkMode = true;
  String _userName = 'Bhawana joshi';
  String _userEmail = 'joshibhawana876@gmail.com';

  // Sensor Values
  double _temperature = 25.4;
  double _humidity = 44.0;
  int _smoke = 53;
  bool _isFlameDetected = false;

  // System Status
  String _riskLevel = 'Normal'; // Normal, Warning, FIRE!
  String _detectionMode = 'Monitoring'; // Monitoring, Test Mode
  String _suppressionState = 'Armed'; // Armed, Disarmed, ACTIVE
  bool _isConnected = true; // Shows green dot on dashboard if connected to ESP32 or simulation active

  // Uptime and timers
  int _uptimeSeconds = 3534; // 00:58:54 to start, matching mockup!
  Timer? _sensorTimer;
  Timer? _uptimeTimer;

  // Incident log list (pre-populated with items matching mockup)
  final List<Map<String, dynamic>> _incidentLogs = [
    {
      'status': 'Resolved',
      'type': 'FIRE/SMK',
      'temp': 73.0,
      'smoke': 446,
      'humidity': 44,
      'timestamp': '22/06/2026, 22:45:30',
      'duration': 'cleaned in 1s',
    },
    {
      'status': 'Resolved',
      'type': 'POSSIBLE',
      'temp': 67.9,
      'smoke': 393,
      'humidity': 44,
      'timestamp': '22/06/2026, 22:38:10',
      'duration': 'cleaned in 1s',
    }
  ];

  // Graph historical data - initialized with the exact wave shape from Mockup 2
  final List<double> _timelineData = [
    20.0, 25.0, 32.0, 32.0, 32.0, 24.0, 16.0, 28.0, 48.0, 48.0, 48.0, 35.0, 25.0, 25.0, 25.0
  ];

  // Track the timestamp when a fire started, for resolving logs
  DateTime? _fireStartTime;

  // Getters
  double get tempAlarm => _tempAlarm;
  double get tempWarn => _tempWarn;
  int get smokeAlarm => _smokeAlarm;
  int get smokeWarn => _smokeWarn;

  double get temperature => _temperature;
  double get humidity => _humidity;
  int get smoke => _smoke;
  bool get isFlameDetected => _isFlameDetected;

  String get riskLevel => _riskLevel;
  String get detectionMode => _detectionMode;
  String get suppressionState => _suppressionState;
  bool get isConnected => _isConnected;
  bool get isSimulationMode => _esp32Service.isSimulationMode;
  String get esp32IpAddress => _esp32Service.ipAddress;
  List<Map<String, dynamic>> get incidentLogs => List.unmodifiable(_incidentLogs);
  List<double> get timelineData => _timelineData;
  bool get isDarkMode => _isDarkMode;
  String get userName => _userName;
  String get userEmail => _userEmail;

  String get formattedUptime {
    final int hours = _uptimeSeconds ~/ 3600;
    final int minutes = (_uptimeSeconds % 3600) ~/ 60;
    final int seconds = _uptimeSeconds % 60;
    
    final String hStr = hours.toString().padLeft(2, '0');
    final String mStr = minutes.toString().padLeft(2, '0');
    final String sStr = seconds.toString().padLeft(2, '0');
    
    return '$hStr:$mStr:$sStr';
  }

  FireGuardController() {
    _loadSettings();
    _startUptimeCounter();
    startUpdates();
  }

  /// Load thresholds and IP address from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _tempAlarm = prefs.getDouble('tempAlarm') ?? 60.0;
      _tempWarn = prefs.getDouble('tempWarn') ?? 45.0;
      _smokeAlarm = prefs.getInt('smokeAlarm') ?? 200;
      _smokeWarn = prefs.getInt('smokeWarn') ?? 100;
      _isDarkMode = prefs.getBool('isDarkMode') ?? true;
      _userName = prefs.getString('userName') ?? 'Bhawana joshi';
      _userEmail = prefs.getString('userEmail') ?? 'joshibhawana876@gmail.com';
      
      final savedIp = prefs.getString('esp32Ip') ?? '';
      _esp32Service.ipAddress = savedIp;

      // Load persisted incident logs
      final String? logsJson = prefs.getString('incidentLogs');
      if (logsJson != null) {
        final List<dynamic> decoded = json.decode(logsJson);
        _incidentLogs.clear();
        for (var item in decoded) {
          if (item is Map<String, dynamic>) {
            _incidentLogs.add(item);
          } else if (item is Map) {
            _incidentLogs.add(Map<String, dynamic>.from(item));
          }
        }
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint("Failed loading settings: $e");
    }
  }

  /// Save threshold values to SharedPreferences
  Future<void> saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('tempAlarm', _tempAlarm);
      await prefs.setDouble('tempWarn', _tempWarn);
      await prefs.setInt('smokeAlarm', _smokeAlarm);
      await prefs.setInt('smokeWarn', _smokeWarn);
      await prefs.setString('esp32Ip', _esp32Service.ipAddress);
    } catch (e) {
      debugPrint("Failed saving settings: $e");
    }
  }

  /// Save incident logs to SharedPreferences
  Future<void> _saveLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = json.encode(_incidentLogs);
      await prefs.setString('incidentLogs', encoded);
    } catch (e) {
      debugPrint("Error saving logs: $e");
    }
  }

  /// Purge all incident logs
  Future<void> clearLogs() async {
    _incidentLogs.clear();
    await _saveLogs();
    notifyListeners();
  }

  /// Start the uptime ticker (1-second intervals)
  void _startUptimeCounter() {
    _uptimeTimer?.cancel();
    _uptimeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _uptimeSeconds++;
      notifyListeners();
    });
  }

  /// Start fetching data from ESP32 or running simulation loop
  void startUpdates() {
    _sensorTimer?.cancel();
    // Poll every 2 seconds
    _sensorTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _fetchAndUpdateSensorValues();
    });
  }

  /// Fetch latest readings and run analysis
  Future<void> _fetchAndUpdateSensorValues() async {
    try {
      final readings = await _esp32Service.fetchSensorData();
      _temperature = readings['temperature'] ?? 25.4;
      _humidity = readings['humidity'] ?? 44.0;
      _smoke = readings['smoke'] ?? 53;
      _isFlameDetected = readings['flame'] ?? false;
      _isConnected = true;
      
      _analyzeReadings();
    } catch (e) {
      // If fetching fails in Hardware mode, fall back to Simulation and warn
      _isConnected = false;
      debugPrint("ESP32 Connection Error: $e. Falling back to simulation.");
    }
    
    // Add current temp to history (keep list limited to last 30 values)
    _timelineData.add(_temperature);
    if (_timelineData.length > 30) {
      _timelineData.removeAt(0);
    }

    notifyListeners();
  }

  /// Run state machine logic: check warning/alarm levels and dispenses water
  void _analyzeReadings() {
    final bool isEmergency = _isFlameDetected || _temperature >= _tempAlarm || _smoke >= _smokeAlarm;
    final bool isWarning = _temperature >= _tempWarn || _smoke >= _smokeWarn;

    if (isEmergency) {
      if (_riskLevel != 'FIRE!') {
        _riskLevel = 'FIRE!';
        _fireStartTime = DateTime.now();

        // Trigger Dispenser relay on ESP32
        if (_suppressionState == 'Armed') {
          _suppressionState = 'ACTIVE';
          _esp32Service.triggerDispenser(true);
        }

        // Show push/local notification
        _notificationService.showFireAlertNotification(temp: _temperature, smoke: _smoke);

        // Add active Incident Log entry
        final timestampStr = _getFormattedCurrentDateTime();
        _incidentLogs.insert(0, {
          'status': 'Active',
          'type': _isFlameDetected ? 'FLAME' : 'FIRE/SMK',
          'temp': _temperature,
          'smoke': _smoke,
          'humidity': _humidity,
          'timestamp': timestampStr,
          'duration': 'active',
        });
        _saveLogs();
      } else {
        // If already in fire state, update active log data dynamically
        if (_incidentLogs.isNotEmpty && _incidentLogs[0]['status'] == 'Active') {
          _incidentLogs[0]['temp'] = _temperature;
          _incidentLogs[0]['smoke'] = _smoke;
        }
      }
    } else if (isWarning) {
      if (_riskLevel == 'FIRE!') {
        _resolveFireAlarm();
      }
      
      if (_riskLevel != 'Warning') {
        _riskLevel = 'Warning';
        _notificationService.showWarningNotification(temp: _temperature, smoke: _smoke);
      }
    } else {
      // Normal state
      if (_riskLevel == 'FIRE!') {
        _resolveFireAlarm();
      }
      _riskLevel = 'Normal';
    }
  }

  /// Reset water dispenser and record resolution duration in the log
  void _resolveFireAlarm() {
    if (_suppressionState == 'ACTIVE') {
      _suppressionState = 'Armed';
      _esp32Service.triggerDispenser(false);
    }
    
    if (_fireStartTime != null && _incidentLogs.isNotEmpty && _incidentLogs[0]['status'] == 'Active') {
      final difference = DateTime.now().difference(_fireStartTime!);
      final durationStr = 'cleaned in ${difference.inSeconds}s';
      
      _incidentLogs[0]['status'] = 'Resolved';
      _incidentLogs[0]['duration'] = durationStr;
      _saveLogs();
    }
    _fireStartTime = null;
  }

  /// Sets the ESP32 IP address and connects to it
  Future<bool> setEsp32Ip(String ip) async {
    _esp32Service.ipAddress = ip;
    await saveSettings();
    
    if (ip.isEmpty) {
      _isConnected = true;
      notifyListeners();
      return true;
    }

    // Try a ping check
    try {
      final readings = await _esp32Service.fetchSensorData();
      _isConnected = true;
      _temperature = readings['temperature'] ?? 25.4;
      _humidity = readings['humidity'] ?? 44.0;
      _smoke = readings['smoke'] ?? 53;
      _isFlameDetected = readings['flame'] ?? false;
      notifyListeners();
      return true;
    } catch (e) {
      _esp32Service.isSimulationMode = true; // Fallback
      _isConnected = false;
      notifyListeners();
      return false;
    }
  }

  /// Configures alert thresholds
  void updateThresholds({
    required double tempAlarm,
    required double tempWarn,
    required int smokeAlarm,
    required int smokeWarn,
  }) {
    _tempAlarm = tempAlarm;
    _tempWarn = tempWarn;
    _smokeAlarm = smokeAlarm;
    _smokeWarn = smokeWarn;
    saveSettings();
    _analyzeReadings();
    notifyListeners();
  }

  /// Toggle application theme mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isDarkMode', _isDarkMode);
    } catch (e) {
      debugPrint("Failed saving theme: $e");
    }
  }

  /// Update user profile data
  Future<void> updateProfile({required String name, required String email}) async {
    _userName = name;
    _userEmail = email;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', name);
      await prefs.setString('userEmail', email);
    } catch (e) {
      debugPrint("Failed saving profile details: $e");
    }
  }

  /// Toggle suppression state (Armed <-> Disarmed)
  void toggleSuppression() {
    if (_suppressionState == 'ACTIVE') {
      // Turn off active dispenser first
      _resolveFireAlarm();
    } else if (_suppressionState == 'Armed') {
      _suppressionState = 'Disarmed';
    } else {
      _suppressionState = 'Armed';
    }
    notifyListeners();
  }

  /// Toggle detection mode
  void toggleDetectionMode() {
    if (_detectionMode == 'Monitoring') {
      _detectionMode = 'Test Mode';
    } else {
      _detectionMode = 'Monitoring';
    }
    notifyListeners();
  }

  /// Simulate specific states (Normal, Warning, Fire) for demonstration
  void simulateState(String state) {
    if (state == 'Fire') {
      _esp32Service.isSimulationMode = true;
      _esp32Service.setSimulationBaselines(
        temperature: 73.0,
        humidity: 44.0,
        smoke: 446,
        flame: true,
      );
    } else if (state == 'Warning') {
      _esp32Service.isSimulationMode = true;
      _esp32Service.setSimulationBaselines(
        temperature: 48.0,
        humidity: 44.0,
        smoke: 120,
        flame: false,
      );
    } else {
      // Normal state simulation
      _esp32Service.isSimulationMode = true;
      _esp32Service.setSimulationBaselines(
        temperature: 25.4,
        humidity: 44.0,
        smoke: 53,
        flame: false,
      );
    }
    // Instantly fetch to run checks
    _fetchAndUpdateSensorValues();
  }

  /// Helper to format date-time
  String _getFormattedCurrentDateTime() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final year = now.year;
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final sec = now.second.toString().padLeft(2, '0');
    return '$day/$month/$year, $hour:$min:$sec';
  }

  @override
  void dispose() {
    _sensorTimer?.cancel();
    _uptimeTimer?.cancel();
    super.dispose();
  }
}
