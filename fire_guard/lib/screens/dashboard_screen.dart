import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fire_guard_controller.dart';
import '../widgets/timeline_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Opens the simulation control sheet
  void _showSimulateSheet(BuildContext context, FireGuardController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161920),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Simulation & Device Controls',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF2D323E)),
                const SizedBox(height: 12),
                
                // Simulation Presets
                const Text(
                  'SIMULATION PRESETS',
                  style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
                const SizedBox(height: 10),
                
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          controller.simulateState('Normal');
                          Navigator.pop(context);
                          _showToast(context, 'Simulation: Normal state active');
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Normal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE65100),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          controller.simulateState('Warning');
                          Navigator.pop(context);
                          _showToast(context, 'Simulation: High values Warning active');
                        },
                        icon: const Icon(Icons.warning_amber_outlined, size: 18),
                        label: const Text('Warning'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB71C1C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          controller.simulateState('Fire');
                          Navigator.pop(context);
                          _showToast(context, '🚨 Emergency Simulation: Fire detected!');
                        },
                        icon: const Icon(Icons.local_fire_department, size: 18),
                        label: const Text('FIRE!'),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Hardware Pairing Trigger
                const Text(
                  'HARDWARE INTERFACE',
                  style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
                const SizedBox(height: 10),
                
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E222B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.settings_ethernet, color: Color(0xFFFF5252)),
                  ),
                  title: const Text('Pair ESP32 Device', style: TextStyle(color: Colors.white, fontSize: 14)),
                  subtitle: Text(
                    controller.esp32IpAddress.isEmpty 
                        ? 'Not paired (Simulation Mode)' 
                        : 'IP Address: ${controller.esp32IpAddress}',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    Navigator.pop(context);
                    _showPairEspDialog(context, controller);
                  },
                ),
                
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // Toast Helper
  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Opens ESP32 IP input dialog
  void _showPairEspDialog(BuildContext context, FireGuardController controller) {
    final ipController = TextEditingController(text: controller.esp32IpAddress);
    bool isConnecting = false;

    showDialog(
      context: context,
      barrierDismissible: !isConnecting,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E222B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2D323E)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.wifi_find, color: Color(0xFFFF5252)),
                  const SizedBox(width: 12),
                  const Text('Pair ESP32 Device', style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter ESP32 server IP address:',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ipController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'e.g. 192.168.1.100',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                      filled: true,
                      fillColor: const Color(0xFF13161C),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2D323E)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFFF5252)),
                      ),
                    ),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Leave blank to return to Simulation.',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isConnecting ? null : () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF5252)),
                  onPressed: isConnecting
                      ? null
                      : () async {
                          setState(() {
                            isConnecting = true;
                          });
                          final bool connected = await controller.setEsp32Ip(ipController.text);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  connected
                                      ? (ipController.text.isEmpty
                                          ? 'Simulation Mode active.'
                                          : 'Connected to ESP32 successfully!')
                                      : 'ESP32 not found. Reverted to simulation.',
                                ),
                                backgroundColor: connected ? Colors.green[800] : Colors.orange[800],
                              ),
                            );
                          }
                        },
                  child: isConnecting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Connect', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Opens thresholds adjustment bottom sheet
  void _showThresholdsSheet(BuildContext context, FireGuardController controller) {
    double tempAlarmVal = controller.tempAlarm;
    double tempWarnVal = controller.tempWarn;
    int smokeAlarmVal = controller.smokeAlarm;
    int smokeWarnVal = controller.smokeWarn;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161920),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Adjust Alarm Thresholds',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            controller.updateThresholds(
                              tempAlarm: tempAlarmVal,
                              tempWarn: tempWarnVal,
                              smokeAlarm: smokeAlarmVal,
                              smokeWarn: smokeWarnVal,
                            );
                            Navigator.pop(context);
                            _showToast(context, 'Thresholds updated successfully');
                          },
                          child: const Text('Save', style: TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFF2D323E)),
                    const SizedBox(height: 16),
                    
                    // Temp Alarm
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Temperature Alarm Trigger', style: TextStyle(color: Colors.white, fontSize: 14)),
                        Text('${tempAlarmVal.toStringAsFixed(1)} °C', style: const TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: tempAlarmVal,
                      min: 40.0,
                      max: 100.0,
                      activeColor: const Color(0xFFFF5252),
                      inactiveColor: const Color(0xFF2D323E),
                      onChanged: (val) {
                        setSheetState(() {
                          tempAlarmVal = val;
                          if (tempWarnVal >= tempAlarmVal) {
                            tempWarnVal = tempAlarmVal - 5;
                          }
                        });
                      },
                    ),

                    // Temp Warn
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Temperature Warning Level', style: TextStyle(color: Colors.white, fontSize: 14)),
                        Text('${tempWarnVal.toStringAsFixed(1)} °C', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: tempWarnVal,
                      min: 20.0,
                      max: 80.0,
                      activeColor: Colors.orange,
                      inactiveColor: const Color(0xFF2D323E),
                      onChanged: (val) {
                        setSheetState(() {
                          tempWarnVal = val;
                          if (tempWarnVal >= tempAlarmVal) {
                            tempAlarmVal = tempWarnVal + 5;
                          }
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Smoke Alarm
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Smoke Alarm Trigger', style: TextStyle(color: Colors.white, fontSize: 14)),
                        Text('$smokeAlarmVal ppm', style: const TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: smokeAlarmVal.toDouble(),
                      min: 100.0,
                      max: 600.0,
                      activeColor: const Color(0xFFFF5252),
                      inactiveColor: const Color(0xFF2D323E),
                      onChanged: (val) {
                        setSheetState(() {
                          smokeAlarmVal = val.toInt();
                          if (smokeWarnVal >= smokeAlarmVal) {
                            smokeWarnVal = smokeAlarmVal - 20;
                          }
                        });
                      },
                    ),

                    // Smoke Warn
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Smoke Warning Level', style: TextStyle(color: Colors.white, fontSize: 14)),
                        Text('$smokeWarnVal ppm', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: smokeWarnVal.toDouble(),
                      min: 30.0,
                      max: 400.0,
                      activeColor: Colors.orange,
                      inactiveColor: const Color(0xFF2D323E),
                      onChanged: (val) {
                        setSheetState(() {
                          smokeWarnVal = val.toInt();
                          if (smokeWarnVal >= smokeAlarmVal) {
                            smokeAlarmVal = smokeWarnVal + 20;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<FireGuardController>(context);
    final String risk = controller.riskLevel;

    // Define colors/text according to alert state
    Color bannerBgColor = const Color(0xFF00291B); // dark green
    Color bannerTextColor = const Color(0xFF00E676); // green
    Color bannerBorderColor = const Color(0xFF00593B);
    String bannerText = 'No fire detected — area is safe';
    IconData bannerIcon = Icons.info_outline;

    if (risk == 'Warning') {
      bannerBgColor = const Color(0xFF3E2723); // dark orange/brown
      bannerTextColor = Colors.orangeAccent;
      bannerBorderColor = const Color(0xFF5D4037);
      bannerText = 'Warning — high temp or smoke levels!';
      bannerIcon = Icons.warning_amber_outlined;
    } else if (risk == 'FIRE!') {
      bannerBgColor = const Color(0xFF310C0C); // dark red
      bannerTextColor = const Color(0xFFFF5252); // red
      bannerBorderColor = const Color(0xFF6B1515);
      bannerText = 'FIRE DETECTED — WATER DISPENSING';
      bannerIcon = Icons.error_outline;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115), // Deep Dark Background
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E222B),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.terminal, color: Colors.orange, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'Pyro Console',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                elevation: 0,
              ),
              onPressed: () => _showSimulateSheet(context, controller),
              child: const Text(
                'Simulate',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // 1. Alert Status Banner
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: bannerBgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: bannerBorderColor, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(bannerIcon, color: bannerTextColor, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        bannerText,
                        style: TextStyle(
                          color: bannerTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. Sensor Grid (3 Cards)
              Row(
                children: [
                  // Temperature Card
                  Expanded(
                    child: _buildSensorCard(
                      title: 'Temperature',
                      value: '${controller.temperature} °C',
                      progress: (controller.temperature / 100.0).clamp(0.0, 1.0),
                      progressColor: controller.temperature >= controller.tempAlarm
                          ? const Color(0xFFFF5252)
                          : (controller.temperature >= controller.tempWarn ? Colors.orange : Colors.green),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Humidity Card
                  Expanded(
                    child: _buildSensorCard(
                      title: 'Humidity',
                      value: '${controller.humidity} %',
                      progress: (controller.humidity / 100.0).clamp(0.0, 1.0),
                      progressColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Smoke Card
                  Expanded(
                    child: _buildSensorCard(
                      title: 'Smoke',
                      value: '${controller.smoke}',
                      progress: (controller.smoke / 500.0).clamp(0.0, 1.0),
                      progressColor: controller.smoke >= controller.smokeAlarm
                          ? const Color(0xFFFF5252)
                          : (controller.smoke >= controller.smokeWarn ? Colors.orange : Colors.green),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3. Historical Line Chart
              TimelineChart(
                data: controller.timelineData,
                warnThreshold: controller.tempWarn,
                alarmThreshold: controller.tempAlarm,
              ),
              const SizedBox(height: 24),

              // 4. SYSTEM STATUS Table Section
              const Text(
                'SYSTEM STATUS',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              
              // Status Panel Box
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF161920),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2D323E), width: 1),
                ),
                child: Column(
                  children: [
                    _buildStatusRow(
                      label: 'Risk level',
                      value: controller.riskLevel,
                      valueColor: controller.riskLevel == 'FIRE!'
                          ? const Color(0xFFFF5252)
                          : (controller.riskLevel == 'Warning' ? Colors.orange : Colors.green),
                      isInteractive: false,
                    ),
                    _buildStatusRow(
                      label: 'Detection mode',
                      value: controller.detectionMode,
                      valueColor: Colors.white,
                      isInteractive: true,
                      onTap: () {
                        controller.toggleDetectionMode();
                        _showToast(context, 'Detection Mode: ${controller.detectionMode}');
                      },
                    ),
                    _buildStatusRow(
                      label: 'Suppression',
                      value: controller.suppressionState,
                      valueColor: controller.suppressionState == 'ACTIVE'
                          ? const Color(0xFFFF5252)
                          : (controller.suppressionState == 'Armed' ? Colors.orange : Colors.grey),
                      isInteractive: true,
                      onTap: () {
                        controller.toggleSuppression();
                        _showToast(context, 'Suppression State: ${controller.suppressionState}');
                      },
                    ),
                    _buildStatusRow(
                      label: 'Fire sensor',
                      value: controller.isFlameDetected ? 'FIRE DETECTED' : 'Clear',
                      valueColor: controller.isFlameDetected ? const Color(0xFFFF5252) : Colors.green,
                      isInteractive: false,
                    ),
                    _buildStatusRow(
                      label: 'Connectivity',
                      value: controller.isSimulationMode 
                          ? 'Simulation Mode' 
                          : 'ESP32 Wi-Fi - 96%',
                      valueColor: controller.isConnected ? const Color(0xFF00E676) : Colors.orange,
                      isInteractive: true,
                      onTap: () => _showPairEspDialog(context, controller),
                    ),
                    _buildStatusRow(
                      label: 'Uptime',
                      value: controller.formattedUptime,
                      valueColor: Colors.white,
                      isInteractive: false,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 5. ALERT THRESHOLDS Section (tappable to edit)
              GestureDetector(
                onTap: () => _showThresholdsSheet(context, controller),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ALERT THRESHOLDS',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Icon(Icons.edit, color: Colors.white.withOpacity(0.3), size: 14),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF161920),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF2D323E), width: 1),
                      ),
                      child: Column(
                        children: [
                          _buildThresholdRow(Icons.thermostat, 'Temp alarm', '${controller.tempAlarm.toStringAsFixed(0)} °C'),
                          _buildThresholdRow(Icons.cloud_queue, 'Smoke alarm', '${controller.smokeAlarm} ppm'),
                          _buildThresholdRow(Icons.thermostat, 'Temp warn', '${controller.tempWarn.toStringAsFixed(0)} °C'),
                          _buildThresholdRow(Icons.cloud_queue, 'Smoke warn', '${controller.smokeWarn} ppm', isLast: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 6. INCIDENT LOG Section
              const Text(
                'INCIDENT LOG',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              
              controller.incidentLogs.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161920),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF2D323E)),
                      ),
                      child: const Center(
                        child: Text(
                          'No recent incidents logged',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.incidentLogs.length,
                      itemBuilder: (context, index) {
                        final log = controller.incidentLogs[index];
                        return _buildIncidentCard(log);
                      },
                    ),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget to build a Sensor reading card
  Widget _buildSensorCard({
    required String title,
    required String value,
    required double progress,
    required Color progressColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161920),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2D323E), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          
          // Progress level bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF2D323E),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build status table rows
  Widget _buildStatusRow({
    required String label,
    required String value,
    required Color valueColor,
    required bool isInteractive,
    VoidCallback? onTap,
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: isInteractive ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: isLast 
              ? null 
              : const Border(bottom: BorderSide(color: Color(0xFF2D323E), width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (isInteractive) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.sync_alt, color: Colors.white.withOpacity(0.3), size: 14),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build alert threshold rows
  Widget _buildThresholdRow(IconData icon, String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: isLast 
            ? null 
            : const Border(bottom: BorderSide(color: Color(0xFF2D323E), width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 16),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build incident log items
  Widget _buildIncidentCard(Map<String, dynamic> log) {
    final bool isActive = log['status'] == 'Active';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161920),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive 
              ? const Color(0xFFFF5252).withOpacity(0.3) 
              : const Color(0xFF2D323E), 
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Status badge & Event Type label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFFF5252) : Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isActive ? '• Active' : '• Resolved',
                    style: TextStyle(
                      color: isActive ? const Color(0xFFFF5252) : Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Text(
                log['type'] ?? 'FIRE/SMK',
                style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Readings metrics summary
          Text(
            '${log['temp'].toStringAsFixed(1)} °C  ${log['smoke']} ppm  ${log['humidity'].toStringAsFixed(0)}%',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),

          // Bottom Row: Date / Time stamp & duration state
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                log['timestamp'],
                style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
              ),
              Text(
                log['duration'],
                style: TextStyle(
                  color: isActive ? const Color(0xFFFF5252) : Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
