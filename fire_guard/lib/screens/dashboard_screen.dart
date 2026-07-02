import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/fire_guard_controller.dart';
import '../services/auth_service.dart';
import '../widgets/timeline_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  // Sidebar list of options (Icons match mockup)
  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'System Status', 'icon': Icons.insights},
    {'title': 'Alert Threshold', 'icon': Icons.notifications_none},
    {'title': 'Incident Log', 'icon': Icons.description_outlined},
    {'title': 'Profile', 'icon': Icons.person_outline},
    {'title': 'ML & Analytics', 'icon': Icons.psychology_outlined},
    {'title': 'Database', 'icon': Icons.storage_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<FireGuardController>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 960;
    final topPadding = MediaQuery.of(context).padding.top > 0 ? MediaQuery.of(context).padding.top + 16 : 20;

    // Sidebar panel widget (used for persistent sidebar or drawer)
    Widget buildSidebar() {
      final sidebarBg = isDark ? const Color(0xFF0F1115) : const Color(0xFFF1F5F9);
      final activeTextColor = Colors.white;
      final inactiveTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
      final borderColor = isDark ? const Color(0xFF1D2430) : const Color(0xFFE2E8F0);

      return Container(
        width: 250,
        decoration: BoxDecoration(
          color: sidebarBg,
          border: Border(right: BorderSide(color: borderColor, width: 1.5)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Brand Logo & Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7E29),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7E29).withOpacity(0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_fire_department_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FireGuard Pro',
                          style: TextStyle(
                            color: Color(0xFFFF7E29),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          'Monitoring System',
                          style: TextStyle(
                            color: isDark ? const Color(0xFF64748B) : const Color(0xFF475569),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Navigation items list
            Expanded(
              child: ListView.builder(
                itemCount: _menuItems.length,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = index == _selectedIndex;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                        if (!isWideScreen) {
                          Navigator.pop(context); // Close drawer on mobile
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: isSelected
                            ? BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFF8E3C), Color(0xFFF4511E)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF4511E).withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              )
                            : null,
                        child: Row(
                          children: [
                            Icon(
                              item['icon'],
                              color: isSelected ? activeTextColor : inactiveTextColor,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              item['title'],
                              style: TextStyle(
                                color: isSelected ? activeTextColor : inactiveTextColor,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    // Dashboard Header Widget (Matches Image 3)
    Widget buildHeader() {
      final title = _menuItems[_selectedIndex]['title'];
      final headerBg = isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
      final borderBottomColor = isDark ? const Color(0xFF1D2430) : const Color(0xFFE2E8F0);
      final headingColor = isDark ? Colors.white : const Color(0xFF1E293B);

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: headerBg,
          border: Border(bottom: BorderSide(color: borderBottomColor, width: 1.5)),
        ),
        child: Row(
          children: [
            // Drawer menu button on mobile
            if (!isWideScreen) ...[
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              const SizedBox(width: 8),
            ],
            // Screen Titles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'FireGuard Pro Dashboard',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Header Action Elements
            Row(
              children: [
                // Theme Toggle
                IconButton(
                  icon: Icon(
                    controller.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: const Color(0xFFFF7E29),
                  ),
                  tooltip: 'Switch Theme',
                  onPressed: () => controller.toggleTheme(),
                ),
                const SizedBox(width: 8),
                // Alarm Notifications Bell
                Icon(
                  Icons.notifications_none_outlined,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                  size: 22,
                ),
                const SizedBox(width: 16),
                // User Profile Pill (Matches layout BJ badge)
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectedIndex = 3; // Navigate to profile tab
                    });
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF11161D) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: const Color(0xFFFF7E29),
                          child: const Text(
                            'BJ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isWideScreen) ...[
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.userName,
                                style: TextStyle(
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                controller.userEmail,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Logout Icon
                IconButton(
                  icon: const Icon(Icons.logout, size: 20),
                  tooltip: 'Logout',
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Main view builder
    Widget buildBodyView() {
      switch (_selectedIndex) {
        case 0:
          return _SystemStatusView(controller: controller);
        case 1:
          return _AlertThresholdView(controller: controller);
        case 2:
          return _IncidentLogView(controller: controller);
        case 3:
          return _ProfileView(controller: controller);
        case 4:
          return _MLView(controller: controller);
        case 5:
          return _DatabaseView(controller: controller);
        default:
          return const Center(child: Text('Under Construction'));
      }
    }

    return Scaffold(
      drawer: !isWideScreen ? Drawer(child: buildSidebar()) : null,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: Row(
            children: [
              // Persistent Sidebar on Wide Screens
              if (isWideScreen) buildSidebar(),
            // Main content column
            Expanded(
              child: Column(
                children: [
                  buildHeader(),
                  Expanded(
                    child: Container(
                      color: isDark ? const Color(0xFF070A0F) : const Color(0xFFF8FAFC),
                      child: buildBodyView(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// 1. SYSTEM STATUS SUB-VIEW (Matches Image 3)
// -------------------------------------------------------------
class _SystemStatusView extends StatelessWidget {
  final FireGuardController controller;
  const _SystemStatusView({required this.controller});

  void _showPairEspDialog(BuildContext context) {
    final ipController = TextEditingController(text: controller.esp32IpAddress);
    bool isConnecting = false;

    showDialog(
      context: context,
      barrierDismissible: !isConnecting,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF161920) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.settings_ethernet, color: Color(0xFFFF7E29)),
                  const SizedBox(width: 12),
                  Text(
                    'Pair ESP32 Device',
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter ESP32 server IP address:',
                    style: TextStyle(color: isDark ? Colors.white.withOpacity(0.7) : Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ipController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: 'e.g. 192.168.1.100',
                      fillColor: isDark ? const Color(0xFF0F1115) : const Color(0xFFF1F5F9),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF7E29)),
                  onPressed: isConnecting
                      ? null
                      : () async {
                          setState(() {
                            isConnecting = true;
                          });
                          await controller.setEsp32Ip(ipController.text);
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                  child: const Text('Connect', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFire = controller.riskLevel == 'FIRE!';
    final isWarn = controller.riskLevel == 'Warning';

    // Banner Color Configurations based on Risk Level (Matches Image 3 status styling)
    Color bannerColor;
    Color statusDotColor;
    String bannerText;
    String statusTitle;
    if (isFire) {
      bannerColor = isDark ? const Color(0xFF310C0C) : const Color(0xFFFEF2F2);
      statusDotColor = Colors.red;
      bannerText = 'EMERGENCY STATE — AUTOMATIC WATER DISPENSER ACTIVATED';
      statusTitle = 'Critical Emergency: Fire Detected!';
    } else if (isWarn) {
      bannerColor = isDark ? const Color(0xFF2E1B1B) : const Color(0xFFFFFBEB);
      statusDotColor = Colors.orange;
      bannerText = 'Warning: Sensors reporting elevated temperature or smoke levels';
      statusTitle = 'System Warning Active';
    } else {
      bannerColor = isDark ? const Color(0xFF081B15) : const Color(0xFFECFDF5);
      statusDotColor = const Color(0xFF10B981);
      bannerText = 'All systems operational. No fire threats detected.';
      statusTitle = 'All Systems Operational';
    }

    final subtext = '${controller.detectionMode == 'Monitoring' ? 'Monitoring active' : 'Test Mode Active'} • updates every 2s';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Status Banner Alert Container
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bannerColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark 
                    ? (isFire ? Colors.red.withOpacity(0.3) : (isWarn ? Colors.orange.withOpacity(0.3) : const Color(0xFF0F5A3E)))
                    : (isFire ? Colors.red.withOpacity(0.15) : (isWarn ? Colors.orange.withOpacity(0.15) : const Color(0xFF059669).withOpacity(0.15))),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status title row
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusDotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        statusTitle,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bannerText,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtext,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                // Banner Controls: Pause and Simulate — wrap on mobile
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? const Color(0xFF1E222B) : const Color(0xFFE2E8F0),
                          foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          controller.toggleDetectionMode();
                        },
                        child: Text(controller.detectionMode == 'Monitoring' ? 'Pause' : 'Resume', style: const TextStyle(fontSize: 12.5)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFire ? Colors.green[800] : const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          controller.simulateState(isFire ? 'Normal' : 'Fire');
                        },
                        icon: Icon(isFire ? Icons.check : Icons.local_fire_department, size: 16),
                        label: Text(isFire ? 'Reset' : 'Simulate Fire', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // 2. Sensor Cards Grid (Responsive Columns)
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.55,
                children: [
                  // Temperature Card
                  _buildSensorCard(
                    context: context,
                    icon: Icons.thermostat,
                    iconColor: isFire ? Colors.red : (isWarn ? Colors.orange : const Color(0xFF10B981)),
                    title: 'Temperature',
                    subtitle: 'Ambient temperature',
                    status: isFire ? 'CRITICAL' : (isWarn ? 'WARNING' : 'Normal'),
                    statusColor: isFire ? Colors.red : (isWarn ? Colors.orange : const Color(0xFF10B981)),
                    value: '${controller.temperature.toStringAsFixed(1)} °C',
                    progress: (controller.temperature / 100.0).clamp(0.0, 1.0),
                    rangeMin: '0 °C',
                    rangeThreshold: 'Threshold: ${controller.tempAlarm.toStringAsFixed(0)}°C',
                    rangeMax: '100 °C',
                  ),
                  // Humidity Card
                  _buildSensorCard(
                    context: context,
                    icon: Icons.opacity,
                    iconColor: const Color(0xFF10B981),
                    title: 'Humidity',
                    subtitle: 'Relative humidity',
                    status: 'Normal',
                    statusColor: const Color(0xFF10B981),
                    value: '${controller.humidity.toStringAsFixed(1)} %',
                    progress: (controller.humidity / 100.0).clamp(0.0, 1.0),
                    rangeMin: '0 %',
                    rangeThreshold: 'Threshold: 25%',
                    rangeMax: '100 %',
                  ),
                  // Flame Sensor Card
                  _buildSensorCard(
                    context: context,
                    icon: Icons.local_fire_department,
                    iconColor: controller.isFlameDetected ? Colors.red : const Color(0xFF10B981),
                    title: 'Flame Sensor',
                    subtitle: 'Analog reading (0-1023)',
                    status: controller.isFlameDetected ? 'FLAME!' : 'Normal',
                    statusColor: controller.isFlameDetected ? Colors.red : const Color(0xFF10B981),
                    value: controller.isFlameDetected ? '980' : '8',
                    progress: (controller.isFlameDetected ? 980 : 8) / 1023.0,
                    rangeMin: '0',
                    rangeThreshold: 'Threshold: 400',
                    rangeMax: '1023',
                  ),
                  // Smoke Sensor Card
                  _buildSensorCard(
                    context: context,
                    icon: Icons.air,
                    iconColor: controller.smoke >= controller.smokeAlarm ? Colors.red : (controller.smoke >= controller.smokeWarn ? Colors.orange : const Color(0xFF10B981)),
                    title: 'Smoke Sensor',
                    subtitle: 'Smoke concentration',
                    status: controller.smoke >= controller.smokeAlarm ? 'CRITICAL' : (controller.smoke >= controller.smokeWarn ? 'WARNING' : 'Normal'),
                    statusColor: controller.smoke >= controller.smokeAlarm ? Colors.red : (controller.smoke >= controller.smokeWarn ? Colors.orange : const Color(0xFF10B981)),
                    value: '${controller.smoke.toDouble().toStringAsFixed(1)} ppm',
                    progress: (controller.smoke / 1023.0).clamp(0.0, 1.0),
                    rangeMin: '0 ppm',
                    rangeThreshold: 'Threshold: ${controller.smokeAlarm} ppm',
                    rangeMax: '1023 ppm',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // 3. Water Dispenser Control panel (Matches Image 3)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF11161D) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7E29).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_outlined, color: Color(0xFFFF7E29), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Water Dispenser',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Automated fire suppression',
                            style: TextStyle(
                              color: isDark ? const Color(0xFF64748B) : const Color(0xFF475569),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Standby Status pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: controller.suppressionState == 'ACTIVE' 
                            ? Colors.redAccent.withOpacity(0.12)
                            : (isDark ? const Color(0xFF1E222B) : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: controller.suppressionState == 'ACTIVE' 
                              ? Colors.redAccent 
                              : (isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Text(
                        controller.suppressionState.toUpperCase(),
                        style: TextStyle(
                          color: controller.suppressionState == 'ACTIVE' ? Colors.redAccent : Colors.grey,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Middle Status Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF070A0F) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? const Color(0xFF1D2430) : const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Text(
                      controller.suppressionState == 'ACTIVE'
                          ? 'DISPENSER RUNNING — FLOW RATE: 4.2 L/MIN'
                          : (controller.suppressionState == 'Disarmed'
                              ? 'System disarmed — automatic suppression disabled'
                              : 'System on standby'),
                      style: TextStyle(
                        color: controller.suppressionState == 'ACTIVE' 
                            ? Colors.redAccent 
                            : (isDark ? Colors.white.withOpacity(0.5) : const Color(0xFF64748B)),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      controller.suppressionState == 'Disarmed'
                          ? 'Disabled — will not trigger automatically'
                          : 'Ready — auto-activates on fire/smoke detection',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF475569),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.suppressionState == 'ACTIVE' ? Colors.red[800] : (isDark ? const Color(0xFF1E222B) : const Color(0xFFE2E8F0)),
                        foregroundColor: controller.suppressionState == 'ACTIVE' ? Colors.white : (isDark ? Colors.white : const Color(0xFF1E293B)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: BorderSide(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFCBD5E1)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        controller.toggleSuppression();
                      },
                      child: Text(
                        controller.suppressionState == 'ACTIVE' ? 'Manual Off' : 'Manual On',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // 4. Panel Details for Status Row parameters (connectivity logs)
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF11161D) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0), width: 1.5),
            ),
            child: Column(
              children: [
                _buildStatusRow(
                  context: context,
                  label: 'Risk level',
                  value: controller.riskLevel,
                  valueColor: isFire ? Colors.red : (isWarn ? Colors.orange : Colors.green),
                  isInteractive: false,
                ),
                _buildStatusRow(
                  context: context,
                  label: 'Detection mode',
                  value: controller.detectionMode,
                  valueColor: isDark ? Colors.white : Colors.black87,
                  isInteractive: true,
                  onTap: () {
                    controller.toggleDetectionMode();
                  },
                ),
                _buildStatusRow(
                  context: context,
                  label: 'Suppression system',
                  value: controller.suppressionState,
                  valueColor: controller.suppressionState == 'ACTIVE' ? Colors.red : Colors.green,
                  isInteractive: true,
                  onTap: () {
                    controller.toggleSuppression();
                  },
                ),
                _buildStatusRow(
                  context: context,
                  label: 'Connectivity status',
                  value: controller.isSimulationMode 
                      ? 'Simulation Mode active' 
                      : 'ESP32 Connected (${controller.esp32IpAddress})',
                  valueColor: controller.isConnected ? Colors.green : Colors.orange,
                  isInteractive: true,
                  onTap: () => _showPairEspDialog(context),
                ),
                _buildStatusRow(
                  context: context,
                  label: 'System Uptime',
                  value: controller.formattedUptime,
                  valueColor: isDark ? Colors.white : Colors.black87,
                  isInteractive: false,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sensor Card Builder
  Widget _buildSensorCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required String value,
    required double progress,
    required String rangeMin,
    required String rangeThreshold,
    required String rangeMax,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF11161D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1D2430) : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: iconColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          // Large value
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Level Bar
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: isDark ? const Color(0xFF1D2430) : const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                ),
              ),
              const SizedBox(height: 6),
              // Gauge indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rangeMin, style: const TextStyle(color: Colors.grey, fontSize: 9)),
                  Text(rangeThreshold, style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  Text(rangeMax, style: const TextStyle(color: Colors.grey, fontSize: 9)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow({
    required BuildContext context,
    required String label,
    required String value,
    required Color valueColor,
    required bool isInteractive,
    VoidCallback? onTap,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: isInteractive ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: isLast 
              ? null 
              : Border(bottom: BorderSide(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0), width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 3,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: valueColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (isInteractive) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.sync_alt,
                      color: isDark ? Colors.white30 : Colors.black26,
                    size: 13,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// 2. ALERT THRESHOLD SUB-VIEW (Matches Image 4)
// -------------------------------------------------------------
class _AlertThresholdView extends StatefulWidget {
  final FireGuardController controller;
  const _AlertThresholdView({required this.controller});

  @override
  State<_AlertThresholdView> createState() => _AlertThresholdViewState();
}

class _AlertThresholdViewState extends State<_AlertThresholdView> {
  late double _tempAlarm;
  late double _tempWarn;
  late int _smokeAlarm;
  late int _smokeWarn;

  @override
  void initState() {
    super.initState();
    _initValues();
  }

  void _initValues() {
    _tempAlarm = widget.controller.tempAlarm;
    _tempWarn = widget.controller.tempWarn;
    _smokeAlarm = widget.controller.smokeAlarm;
    _smokeWarn = widget.controller.smokeWarn;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configure Alert Thresholds',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Adjust the sensor thresholds that trigger fire alerts and water dispenser activation.',
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 700 ? 2 : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                childAspectRatio: 2.1,
                children: [
                  // Temperature Alarm Card
                  _buildSliderCard(
                    icon: Icons.thermostat,
                    title: 'Temperature Threshold',
                    subtitle: 'Alert when temp exceeds this value',
                    valueStr: '${_tempAlarm.toStringAsFixed(0)}°C',
                    min: 25.0,
                    max: 90.0,
                    sliderVal: _tempAlarm,
                    onChanged: (val) {
                      setState(() {
                        _tempAlarm = val;
                        if (_tempWarn >= _tempAlarm) {
                          _tempWarn = _tempAlarm - 5.0;
                        }
                      });
                    },
                    minLabel: '25°C',
                    maxLabel: '90°C',
                  ),
                  // Humidity Alarm Card
                  _buildSliderCard(
                    icon: Icons.opacity,
                    title: 'Humidity Threshold',
                    subtitle: 'Alert when humidity drops below this value',
                    valueStr: '${_tempWarn.toStringAsFixed(0)}%',
                    min: 10.0,
                    max: 70.0,
                    sliderVal: _tempWarn,
                    onChanged: (val) {
                      setState(() {
                        _tempWarn = val;
                        if (_tempWarn >= _tempAlarm) {
                          _tempAlarm = _tempWarn + 5.0;
                        }
                      });
                    },
                    minLabel: '10%',
                    maxLabel: '70%',
                  ),
                  // Flame Sensor Card (Mocked visual adjustment slider)
                  _buildSliderCard(
                    icon: Icons.local_fire_department,
                    title: 'Flame Sensor Threshold',
                    subtitle: 'Alert when flame reading exceeds this value',
                    valueStr: '400',
                    min: 50.0,
                    max: 900.0,
                    sliderVal: 400.0,
                    onChanged: (val) {}, // Static for mockup values representation
                    minLabel: '50',
                    maxLabel: '900',
                  ),
                  // Smoke Sensor Card
                  _buildSliderCard(
                    icon: Icons.air,
                    title: 'Smoke Threshold',
                    subtitle: 'Alert when smoke ppm exceeds this value',
                    valueStr: '$_smokeAlarm ppm',
                    min: 50.0,
                    max: 900.0,
                    sliderVal: _smokeAlarm.toDouble(),
                    onChanged: (val) {
                      setState(() {
                        _smokeAlarm = val.toInt();
                        if (_smokeWarn >= _smokeAlarm) {
                          _smokeWarn = _smokeAlarm - 20;
                        }
                      });
                    },
                    minLabel: '50 ppm',
                    maxLabel: '900 ppm',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          
          // Action Buttons (Matches Image 4 styling)
          Row(
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8E3C), Color(0xFFF4511E)],
                  ),
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    widget.controller.updateThresholds(
                      tempAlarm: _tempAlarm,
                      tempWarn: _tempWarn,
                      smokeAlarm: _smokeAlarm,
                      smokeWarn: _smokeWarn,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Threshold values saved successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.save_outlined, color: Colors.white, size: 16),
                  label: const Text('Save Thresholds', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  side: BorderSide(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
                onPressed: () {
                  setState(() {
                    _tempAlarm = 60.0;
                    _tempWarn = 45.0;
                    _smokeAlarm = 200;
                    _smokeWarn = 100;
                  });
                  widget.controller.updateThresholds(
                    tempAlarm: 60.0,
                    tempWarn: 45.0,
                    smokeAlarm: 200,
                    smokeWarn: 100,
                  );
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset Defaults', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliderCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String valueStr,
    required double min,
    required double max,
    required double sliderVal,
    required ValueChanged<double> onChanged,
    required String minLabel,
    required String maxLabel,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11161D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7E29).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFFFF7E29), size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: isDark ? Colors.white : const Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 10.5)),
                  ],
                ),
              ),
              Text(
                valueStr,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFFF7E29),
                  inactiveTrackColor: isDark ? const Color(0xFF1D2430) : const Color(0xFFE2E8F0),
                  thumbColor: const Color(0xFFFF7E29),
                  overlayColor: const Color(0xFFFF7E29).withOpacity(0.12),
                  trackHeight: 3,
                ),
                child: Slider(
                  value: sliderVal,
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(minLabel, style: const TextStyle(color: Colors.grey, fontSize: 9)),
                  Text(maxLabel, style: const TextStyle(color: Colors.grey, fontSize: 9)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 3. INCIDENT LOG SUB-VIEW (Matches Image 5)
// -------------------------------------------------------------
class _IncidentLogView extends StatelessWidget {
  final FireGuardController controller;
  const _IncidentLogView({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Count Incident Stats
    final totalEvents = controller.incidentLogs.length;
    final activeAlerts = controller.incidentLogs.where((log) => log['status'] == 'Active').length;
    final resolvedAlerts = controller.incidentLogs.where((log) => log['status'] == 'Resolved').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row of 3 stats chips (Matches Image 5 layout exactly)
          Row(
            children: [
              Expanded(
                child: _buildLogStatsCard(
                  context: context,
                  title: 'Total Events',
                  value: '$totalEvents',
                  borderColor: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0),
                  valueColor: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLogStatsCard(
                  context: context,
                  title: 'Active Alerts',
                  value: '$activeAlerts',
                  borderColor: activeAlerts > 0 ? Colors.redAccent.withOpacity(0.5) : (isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0)),
                  valueColor: activeAlerts > 0 ? Colors.redAccent : (isDark ? Colors.white : const Color(0xFF1E293B)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLogStatsCard(
                  context: context,
                  title: 'Resolved',
                  value: '$resolvedAlerts',
                  borderColor: resolvedAlerts > 0 ? Colors.green.withOpacity(0.5) : (isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0)),
                  valueColor: resolvedAlerts > 0 ? Colors.green : (isDark ? Colors.white : const Color(0xFF1E293B)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Incident Log Panel
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF11161D) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0), width: 1.5),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Incident History',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                  ),
                ),
                Text(
                  'Real-time log of all sensor alerts',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF475569),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 24),
                
                controller.incidentLogs.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_circle_outline, color: Colors.green, size: 40),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No incidents recorded',
                                style: TextStyle(
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'All sensors are within safe thresholds',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.incidentLogs.length,
                        itemBuilder: (context, index) {
                          final log = controller.incidentLogs[index];
                          final isActive = log['status'] == 'Active';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0F1218) : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isActive 
                                    ? Colors.redAccent.withOpacity(0.3) 
                                    : (isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0)),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: isActive ? Colors.redAccent : Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          isActive ? '• Active' : '• Resolved',
                                          style: TextStyle(
                                            color: isActive ? Colors.redAccent : Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      log['type'] ?? 'FIRE/SMK',
                                      style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${log['temp'].toStringAsFixed(1)} °C  ${log['smoke']} ppm  ${log['humidity'].toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(log['timestamp'], style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                    Text(
                                      log['duration'],
                                      style: TextStyle(
                                        color: isActive ? Colors.redAccent : Colors.green,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogStatsCard({
    required BuildContext context,
    required String title,
    required String value,
    required Color borderColor,
    required Color valueColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11161D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(color: valueColor, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: Colors.grey, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 4. PROFILE SUB-VIEW (Added configuration settings)
// -------------------------------------------------------------
class _ProfileView extends StatefulWidget {
  final FireGuardController controller;
  const _ProfileView({required this.controller});

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _profileFormKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _ipController;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.controller.userName);
    _emailController = TextEditingController(text: widget.controller.userEmail);
    _ipController = TextEditingController(text: widget.controller.esp32IpAddress);
    _loadBiometricState();
  }

  void _loadBiometricState() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('fire_guard_users');
    if (jsonStr != null) {
      try {
        final users = Map<String, dynamic>.from(json.decode(jsonStr));
        final normalizedEmail = widget.controller.userEmail.trim().toLowerCase();
        if (users.containsKey(normalizedEmail)) {
          setState(() {
            _biometricEnabled = users[normalizedEmail]['biometricEnabled'] == true;
          });
        }
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF11161D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _profileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: User Profile Settings
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Profile Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email Address'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF7E29)),
                    onPressed: () {
                      widget.controller.updateProfile(name: _nameController.text, email: _emailController.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile details updated!')),
                      );
                    },
                    child: const Text('Save Profile Changes', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 2: Hardware Pairing Settings
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hardware Pairing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text(
                    'Set the local static IP address of your ESP32 controller server. Leave blank to switch back to offline dashboard simulation.',
                    style: TextStyle(color: Colors.grey, fontSize: 11.5),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ipController,
                    decoration: const InputDecoration(
                      labelText: 'ESP32 Server IP Address',
                      hintText: 'e.g. 192.168.1.15',
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF7E29)),
                    onPressed: () async {
                      final success = await widget.controller.setEsp32Ip(_ipController.text);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? (_ipController.text.isEmpty ? 'Simulation active.' : 'Connected to ESP32 device.')
                                  : 'Device connection failed. Reverted to simulation.',
                            ),
                            backgroundColor: success ? Colors.green[800] : Colors.orange[800],
                          ),
                        );
                      }
                    },
                    child: const Text('Pair Device', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 3: Biometric Fingerprint Settings
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.fingerprint, color: Color(0xFFFF7E29), size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Biometric Login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        const Text('Enable fingerprint verification at app startup', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                  Switch(
                    activeColor: const Color(0xFFFF7E29),
                    value: _biometricEnabled,
                    onChanged: (val) async {
                      setState(() {
                        _biometricEnabled = val;
                      });
                      await AuthService.setBiometricEnabled(widget.controller.userEmail, val);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(val ? 'Biometric login enabled!' : 'Biometric login disabled.')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// 5. ML & ANALYTICS SUB-VIEW
// -------------------------------------------------------------
class _MLView extends StatelessWidget {
  final FireGuardController controller;
  const _MLView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Historic Temperature Chart Tweak
          TimelineChart(
            data: controller.timelineData,
            warnThreshold: controller.tempWarn,
            alarmThreshold: controller.tempAlarm,
          ),
          const SizedBox(height: 24),

          // ML Insights & Predictive Metrics Grid
          const Text('Predictive AI Metrics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 600 ? 3 : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 2.0,
                children: [
                  _buildMlMetricCard(
                    context: context,
                    title: 'Risk Index score',
                    value: controller.riskLevel == 'FIRE!' ? '92.4 %' : (controller.riskLevel == 'Warning' ? '48.1 %' : '4.2 %'),
                    icon: Icons.analytics_outlined,
                  ),
                  _buildMlMetricCard(
                    context: context,
                    title: 'Containment probability',
                    value: '99.2 %',
                    icon: Icons.health_and_safety_outlined,
                  ),
                  _buildMlMetricCard(
                    context: context,
                    title: 'Flame correlation',
                    value: controller.isFlameDetected ? 'High Threat' : 'Stable Mode',
                    icon: Icons.grain,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMlMetricCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11161D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
              Icon(icon, color: const Color(0xFFFF7E29), size: 16),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 6. SYSTEM DATABASE SUB-VIEW
// -------------------------------------------------------------
class _DatabaseView extends StatelessWidget {
  final FireGuardController controller;
  const _DatabaseView({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF11161D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Raw Incident Log Database', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                      tooltip: 'Purge Logs',
                      onPressed: () async {
                        await controller.clearLogs();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Database incident records purged!')),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review raw entries recorded locally inside SharedPreferences storage database tables.',
                  style: TextStyle(color: Colors.grey, fontSize: 11.5),
                ),
                const SizedBox(height: 20),
                controller.incidentLogs.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(child: Text('Database is empty.', style: TextStyle(color: Colors.grey))),
                      )
                    : Table(
                        border: TableBorder.all(
                          color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0),
                        ),
                        columnWidths: const {
                          0: FlexColumnWidth(2.5),
                          1: FlexColumnWidth(1.2),
                          2: FlexColumnWidth(1.2),
                          3: FlexColumnWidth(2.2),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E222B) : const Color(0xFFF1F5F9),
                            ),
                            children: const [
                              TableCell(child: Padding(padding: EdgeInsets.all(10), child: Text('Timestamp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)))),
                              TableCell(child: Padding(padding: EdgeInsets.all(10), child: Text('Temp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)))),
                              TableCell(child: Padding(padding: EdgeInsets.all(10), child: Text('Smoke', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)))),
                              TableCell(child: Padding(padding: EdgeInsets.all(10), child: Text('Duration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)))),
                            ],
                          ),
                          ...controller.incidentLogs.map((log) {
                            return TableRow(
                              children: [
                                TableCell(child: Padding(padding: const EdgeInsets.all(10), child: Text(log['timestamp'], style: const TextStyle(fontSize: 11)))),
                                TableCell(child: Padding(padding: const EdgeInsets.all(10), child: Text('${log['temp'].toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 11)))),
                                TableCell(child: Padding(padding: const EdgeInsets.all(10), child: Text('${log['smoke']}', style: const TextStyle(fontSize: 11)))),
                                TableCell(child: Padding(padding: const EdgeInsets.all(10), child: Text(log['duration'], style: const TextStyle(fontSize: 11)))),
                              ],
                            );
                          }),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
