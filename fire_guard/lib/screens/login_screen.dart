import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/fire_guard_controller.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'admin@fireguard.local');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = false;
  bool _isAdminSelected = true;
  bool _isSigningIn = false;
  bool _isSignUpMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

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
                  const Text(
                    'Pair ESP32 Device',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter the IP address of your ESP32 module on the local Wi-Fi network.',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: ipController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.settings_ethernet, color: Color(0xFFFF5252)),
                      hintText: 'e.g. 192.168.1.15',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                      filled: true,
                      fillColor: const Color(0xFF13161C),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2D323E)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFFF5252)),
                      ),
                    ),
                    keyboardType: TextInputType.text,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Leave blank to run in Simulation Mode.',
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isConnecting
                      ? null
                      : () async {
                          setState(() {
                            isConnecting = true;
                          });
                          
                          // Run connection check
                          final bool connected = await controller.setEsp32Ip(ipController.text);
                          
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  connected
                                      ? (ipController.text.isEmpty
                                          ? 'Switched to Simulation Mode.'
                                          : 'Successfully connected to ESP32!')
                                      : 'ESP32 not found. Falling back to Simulation Mode.',
                                ),
                                backgroundColor: connected ? Colors.green[800] : Colors.orange[800],
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        },
                  child: isConnecting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Pair Device'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final emailController = TextEditingController();
    final otpController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();

    int currentStep = 1; // 1: Email, 2: OTP, 3: Reset Password
    String generatedOtp = '';
    String verifiedEmail = '';
    bool isLoading = false;
    String errorMessage = '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E222B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2D323E)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.lock_reset, color: Color(0xFFFF5252)),
                  const SizedBox(width: 12),
                  Text(
                    currentStep == 1
                        ? 'Recover Account'
                        : currentStep == 2
                            ? 'Verify Email'
                            : 'Reset Password',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SizedBox(
                width: 320,
                child: Form(
                  key: dialogFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (errorMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  errorMessage,
                                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (currentStep == 1) ...[
                        Text(
                          'Enter your registered Gmail account to recover your password.',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
                            hintText: 'user@gmail.com',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your Gmail account';
                            }
                            if (!value.contains('@') || !value.contains('.')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ] else if (currentStep == 2) ...[
                        Text(
                          'A 6-digit recovery code has been sent to:\n$verifiedEmail',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        // Simulated Gmail verification code banner
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D47A1).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF1976D2).withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: Color(0xFF42A5F5), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Simulated Gmail Inbox Notification:',
                                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Verification code: $generatedOtp',
                                      style: const TextStyle(color: Color(0xFF90CAF9), fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: otpController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            counterText: '',
                            prefixIcon: const Icon(Icons.pin_outlined, color: Colors.grey),
                            hintText: 'Enter 6-digit code',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter the code';
                            }
                            if (value.length != 6) {
                              return 'Code must be 6 digits';
                            }
                            return null;
                          },
                        ),
                      ] else if (currentStep == 3) ...[
                        Text(
                          'Code verified successfully! Enter your new password.',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: newPasswordController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                            hintText: 'New password',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter new password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: confirmPasswordController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                            hintText: 'Confirm new password',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirm new password';
                            }
                            if (value != newPasswordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          emailController.dispose();
                          otpController.dispose();
                          newPasswordController.dispose();
                          confirmPasswordController.dispose();
                          Navigator.pop(context);
                        },
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          setDialogState(() {
                            isLoading = true;
                            errorMessage = '';
                          });

                          if (dialogFormKey.currentState!.validate()) {
                            if (currentStep == 1) {
                              // Verify if user email exists
                              final exists = await AuthService.userExists(emailController.text);
                              if (exists) {
                                // Generate mock OTP
                                final random = DateTime.now().millisecond;
                                generatedOtp = (100000 + (random % 900000)).toString();
                                verifiedEmail = emailController.text.trim().toLowerCase();
                                setDialogState(() {
                                  currentStep = 2;
                                });
                              } else {
                                setDialogState(() {
                                  errorMessage = 'This Gmail account is not registered.';
                                });
                              }
                            } else if (currentStep == 2) {
                              if (otpController.text == generatedOtp) {
                                setDialogState(() {
                                  currentStep = 3;
                                });
                              } else {
                                setDialogState(() {
                                  errorMessage = 'Incorrect code. Please try again.';
                                });
                              }
                            } else if (currentStep == 3) {
                              final success = await AuthService.resetPassword(
                                verifiedEmail,
                                newPasswordController.text,
                              );
                              if (success) {
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Password reset successful for $verifiedEmail!'),
                                      backgroundColor: Colors.green[800],
                                    ),
                                  );
                                }
                              } else {
                                setDialogState(() {
                                  errorMessage = 'Failed to reset password. Please try again.';
                                });
                              }
                            }
                          }

                          setDialogState(() {
                            isLoading = false;
                          });
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          currentStep == 1
                              ? 'Next'
                              : currentStep == 2
                                  ? 'Verify'
                                  : 'Save Password',
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showBiometricDialog(BuildContext context) {
    final authEmailController = TextEditingController(text: _emailController.text);
    final authPasswordController = TextEditingController();
    final authFormKey = GlobalKey<FormState>();

    bool isSetupMode = false;
    bool isScanning = false;
    double scanProgress = 0.0;
    String statusMessage = 'Place your finger on the sensor below';
    String errorMessage = '';
    Timer? scanTimer;

    List<String> enabledEmails = [];
    
    void loadEnabledEmails(StateSetter setDialogState) async {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('fire_guard_users');
      if (jsonStr != null) {
        try {
          final users = Map<String, dynamic>.from(json.decode(jsonStr));
          final list = <String>[];
          users.forEach((key, val) {
            if (val['biometricEnabled'] == true) {
              list.add(key);
            }
          });
          setDialogState(() {
            enabledEmails = list;
            if (enabledEmails.isEmpty) {
              isSetupMode = true; // Auto-setup if no biometrics are enrolled
            }
          });
        } catch (_) {}
      } else {
        setDialogState(() {
          isSetupMode = true;
        });
      }
    }

    showDialog(
      context: context,
      barrierDismissible: !isScanning,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (enabledEmails.isEmpty && !isSetupMode) {
              loadEnabledEmails(setDialogState);
            }

            void startFingerprintScan(String email, {bool isRegistering = false}) {
              setDialogState(() {
                isScanning = true;
                scanProgress = 0.0;
                errorMessage = '';
                statusMessage = isRegistering ? 'Registering fingerprint...' : 'Scanning fingerprint...';
              });

              scanTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) async {
                setDialogState(() {
                  scanProgress += 0.2;
                });
                if (scanProgress >= 1.0) {
                  timer.cancel();
                  if (isRegistering) {
                    await AuthService.setBiometricEnabled(email, true);
                    setDialogState(() {
                      isScanning = false;
                      isSetupMode = false;
                      statusMessage = 'Biometric registration complete!';
                    });
                    loadEnabledEmails(setDialogState);
                  } else {
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Authenticated via fingerprint as $email!'),
                          backgroundColor: Colors.green[800],
                        ),
                      );
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    }
                  }
                }
              });
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF161920),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2D323E)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.fingerprint, color: Color(0xFFFF5252), size: 24),
                  const SizedBox(width: 12),
                  Text(
                    isSetupMode ? 'Setup Fingerprint' : 'Biometric Login',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 320,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (errorMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                          ),
                          child: Text(
                            errorMessage,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      if (!isSetupMode && !isScanning) ...[
                        if (enabledEmails.isNotEmpty) ...[
                          Text(
                            'Select account and tap scanner to authenticate:',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          ...enabledEmails.map((email) {
                            return Card(
                              color: const Color(0xFF1E222B),
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: Color(0xFF2D323E)),
                              ),
                              child: ListTile(
                                leading: const Icon(Icons.account_circle_outlined, color: Colors.grey),
                                title: Text(email, style: const TextStyle(color: Colors.white, fontSize: 13)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 12),
                                onTap: () {
                                  startFingerprintScan(email);
                                },
                              ),
                            );
                          }),
                        ],
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              isSetupMode = true;
                            });
                          },
                          icon: const Icon(Icons.add, size: 16, color: Color(0xFF3B82F6)),
                          label: const Text('Setup new fingerprint', style: TextStyle(color: Color(0xFF3B82F6), fontSize: 13)),
                        )
                      ] else if (isSetupMode && !isScanning) ...[
                        Form(
                          key: authFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Authorize fingerprint setup with account credentials:',
                                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: authEmailController,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: const InputDecoration(
                                  hintText: 'Email/Username',
                                  prefixIcon: Icon(Icons.person_outline, size: 18),
                                ),
                                validator: (val) => val == null || val.isEmpty ? 'Enter email/username' : null,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: authPasswordController,
                                obscureText: true,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: const InputDecoration(
                                  hintText: 'Password',
                                  prefixIcon: Icon(Icons.lock_outline, size: 18),
                                ),
                                validator: (val) => val == null || val.isEmpty ? 'Enter password' : null,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  if (enabledEmails.isNotEmpty)
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(color: Color(0xFF2D323E)),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        onPressed: () {
                                          setDialogState(() {
                                            isSetupMode = false;
                                          });
                                        },
                                        child: const Text('Back', style: TextStyle(color: Colors.white)),
                                      ),
                                    ),
                                  if (enabledEmails.isNotEmpty) const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFFF5252),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      onPressed: () async {
                                        if (authFormKey.currentState!.validate()) {
                                          final success = await AuthService.authenticateUser(
                                            authEmailController.text,
                                            authPasswordController.text,
                                          );
                                          if (success) {
                                            startFingerprintScan(authEmailController.text, isRegistering: true);
                                          } else {
                                            setDialogState(() {
                                              errorMessage = 'Invalid username/email or password.';
                                            });
                                          }
                                        }
                                      },
                                      child: const Text('Next'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ] else if (isScanning) ...[
                        Column(
                          children: [
                            Text(
                              statusMessage,
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 24),
                            // pulsating fingerprint scanning circle
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 100,
                                  height: 100,
                                  child: CircularProgressIndicator(
                                    value: scanProgress,
                                    color: const Color(0xFFFF5252),
                                    backgroundColor: const Color(0xFF2D323E),
                                    strokeWidth: 4,
                                  ),
                                ),
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF5252).withOpacity(0.1 + (scanProgress * 0.2)),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.fingerprint,
                                    size: 48,
                                    color: Color(0xFFFF5252),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${(scanProgress * 100).toInt()}%',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        )
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                if (!isScanning)
                  TextButton(
                    onPressed: () {
                      scanTimer?.cancel();
                      authEmailController.dispose();
                      authPasswordController.dispose();
                      Navigator.pop(context);
                    },
                    child: const Text('Close', style: TextStyle(color: Colors.grey)),
                  )
              ],
            );
          },
        );
      },
    );
  }

  void _showQrScannerDialog(BuildContext context, FireGuardController controller) {
    bool isScanning = true;
    String? scannedIp;
    Timer? scanTimer;
    double laserOffset = 0.0;
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            scanTimer ??= Timer.periodic(const Duration(milliseconds: 50), (timer) {
              setDialogState(() {
                laserOffset = (laserOffset + 4) % 160;
              });
            });

            void processQr(String ip) {
              scanTimer?.cancel();
              setDialogState(() {
                isScanning = false;
                scannedIp = ip;
              });

              // Simulate connection check
              Future.delayed(const Duration(milliseconds: 1200), () async {
                final success = await controller.setEsp32Ip(ip);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Successfully connected to ESP32 at $ip!'
                            : 'Failed to connect to ESP32 at $ip. Falling back to Simulation Mode.',
                      ),
                      backgroundColor: success ? Colors.green[800] : Colors.orange[800],
                    ),
                  );
                }
              });
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF161920),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2D323E)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.qr_code_scanner, color: Color(0xFFFF5252)),
                  const SizedBox(width: 12),
                  const Text(
                    'Scan ESP32 QR Code',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isScanning) ...[
                      Text(
                        'Align the ESP32 connection QR code within the viewfinder frame.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      
                      // Simulated Camera Viewfinder
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          border: Border.all(color: const Color(0xFF2D323E), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 8, left: 8,
                              child: Container(width: 16, height: 16, decoration: const BoxDecoration(
                                border: Border(top: BorderSide(color: Color(0xFFFF5252), width: 3), left: BorderSide(color: Color(0xFFFF5252), width: 3)),
                              )),
                            ),
                            Positioned(
                              top: 8, right: 8,
                              child: Container(width: 16, height: 16, decoration: const BoxDecoration(
                                border: Border(top: BorderSide(color: Color(0xFFFF5252), width: 3), right: BorderSide(color: Color(0xFFFF5252), width: 3)),
                              )),
                            ),
                            Positioned(
                              bottom: 8, left: 8,
                              child: Container(width: 16, height: 16, decoration: const BoxDecoration(
                                border: Border(bottom: BorderSide(color: Color(0xFFFF5252), width: 3), left: BorderSide(color: Color(0xFFFF5252), width: 3)),
                              )),
                            ),
                            Positioned(
                              bottom: 8, right: 8,
                              child: Container(width: 16, height: 16, decoration: const BoxDecoration(
                                border: Border(bottom: BorderSide(color: Color(0xFFFF5252), width: 3), right: BorderSide(color: Color(0xFFFF5252), width: 3)),
                              )),
                            ),
                            
                            // Laser line
                            Positioned(
                              top: 10 + laserOffset,
                              left: 10,
                              right: 10,
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF5252),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFF5252).withOpacity(0.8),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    )
                                  ]
                                ),
                              ),
                            ),
                            
                            const Center(
                              child: Icon(Icons.qr_code, color: Colors.white24, size: 72),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      const Text(
                        'SIMULATED PAYLOADS (CHOOSE ONE):',
                        style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            backgroundColor: const Color(0xFF1E222B),
                            side: const BorderSide(color: Color(0xFF2D323E)),
                            label: const Text('ESP32 Office (192.168.1.15)', style: TextStyle(color: Colors.white, fontSize: 11)),
                            onPressed: () => processQr('192.168.1.15'),
                          ),
                          ActionChip(
                            backgroundColor: const Color(0xFF1E222B),
                            side: const BorderSide(color: Color(0xFF2D323E)),
                            label: const Text('ESP32 Lab (192.168.1.45)', style: TextStyle(color: Colors.white, fontSize: 11)),
                            onPressed: () => processQr('192.168.1.45'),
                          ),
                          ActionChip(
                            backgroundColor: const Color(0xFF1E222B),
                            side: const BorderSide(color: Color(0xFF2D323E)),
                            label: const Text('ESP32 Home (192.168.4.1)', style: TextStyle(color: Colors.white, fontSize: 11)),
                            onPressed: () => processQr('192.168.4.1'),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Icon(Icons.check_circle_outline, color: Colors.green, size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'QR Code Detected!',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'IP Address: $scannedIp',
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Connecting to ESP32...',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFF5252)),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                if (isScanning)
                  TextButton(
                    onPressed: () {
                      scanTimer?.cancel();
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  void _handleSignIn(FireGuardController controller) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSigningIn = true;
      });

      // Query standard local database
      final success = await AuthService.authenticateUser(
        _emailController.text,
        _passwordController.text,
      );

      setState(() {
        _isSigningIn = false;
      });

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully authenticated as ${_emailController.text}!'),
              backgroundColor: Colors.green[800],
            ),
          );
          Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authentication failed. Check credentials.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  void _handleSignUp(FireGuardController controller) async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwords do not match.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      setState(() {
        _isSigningIn = true;
      });

      final success = await AuthService.registerUser(
        _emailController.text,
        _passwordController.text,
      );

      setState(() {
        _isSigningIn = false;
      });

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account successfully created for ${_emailController.text}!'),
              backgroundColor: Colors.green[800],
            ),
          );
          setState(() {
            _isSignUpMode = false;
            _confirmPasswordController.clear();
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('An account with this email/username already exists.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<FireGuardController>(context);
    final bool isOnline = controller.isConnected && !controller.isSimulationMode;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115), 
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFE53935).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFFF5252),
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              
              const Text(
                'FireGuard control panel',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Smart fire detection & suppression system',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isOnline 
                      ? const Color(0xFF003322) 
                      : const Color(0xFF1E222B),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isOnline 
                        ? const Color(0xFF00E676).withOpacity(0.2) 
                        : const Color(0xFF2D323E),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isOnline ? const Color(0xFF00E676) : Colors.orange,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: isOnline ? const Color(0xFF00E676).withOpacity(0.5) : Colors.orange.withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOnline ? 'ESP32 device online' : 'ESP32 simulation mode',
                      style: TextStyle(
                        color: isOnline ? const Color(0xFF00E676) : Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Hide role toggle tabs in Sign Up mode
              if (!_isSignUpMode) ...[
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isAdminSelected = true;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _isAdminSelected 
                                ? Colors.white.withOpacity(0.04) 
                                : Colors.transparent,
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                            border: Border.all(
                              color: _isAdminSelected ? Colors.white : const Color(0xFF2D323E),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: _isAdminSelected ? Colors.white : Colors.grey[600],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Admin',
                                style: TextStyle(
                                  color: _isAdminSelected ? Colors.white : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isAdminSelected = false;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: !_isAdminSelected 
                                ? Colors.white.withOpacity(0.04) 
                                : Colors.transparent,
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
                            border: Border.all(
                              color: !_isAdminSelected ? Colors.white : const Color(0xFF2D323E),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.visibility_outlined,
                                color: !_isAdminSelected ? Colors.white : Colors.grey[600],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Viewer',
                                style: TextStyle(
                                  color: !_isAdminSelected ? Colors.white : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
              ],

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Username or email',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.person_outline, color: Colors.grey[500]),
                        hintText: 'admin@fireguard.local',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your username or email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Password',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[500]),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: Colors.grey[500],
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Confirm Password (Signup only)
                    if (_isSignUpMode) ...[
                      const Text(
                        'Confirm Password',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[500]),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: Colors.grey[500],
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                          hintText: 'Confirm your password',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Remember Me & Forgot Password (Login only)
                    if (!_isSignUpMode)
                      Row(
                        children: [
                          Theme(
                            data: ThemeData(
                              unselectedWidgetColor: const Color(0xFF2D323E),
                            ),
                            child: Checkbox(
                              value: _rememberMe,
                              activeColor: const Color(0xFFFF5252),
                              checkColor: Colors.white,
                              onChanged: (val) {
                                setState(() {
                                  _rememberMe = val ?? false;
                                });
                              },
                            ),
                          ),
                          const Text(
                            'Remember this device',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _showForgotPasswordDialog(context),
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(color: Color(0xFF3B82F6), fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // Sign In / Sign Up Main Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828), 
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isSigningIn
                            ? null
                            : () => _isSignUpMode ? _handleSignUp(controller) : _handleSignIn(controller),
                        child: _isSigningIn
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_isSignUpMode ? Icons.person_add : Icons.login, size: 20),
                                  const SizedBox(width: 10),
                                  Text(
                                    _isSignUpMode ? 'Create account' : 'Sign in',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Switch Account mode text
              Center(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isSignUpMode = !_isSignUpMode;
                      _formKey.currentState?.reset();
                      _emailController.clear();
                      _passwordController.clear();
                      _confirmPasswordController.clear();
                    });
                  },
                  child: RichText(
                    text: TextSpan(
                      text: _isSignUpMode ? 'Already have an account? ' : "Don't have an account? ",
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                      children: [
                        TextSpan(
                          text: _isSignUpMode ? 'Sign In' : 'Create Account',
                          style: const TextStyle(
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  const Expanded(child: Divider(color: Color(0xFF2D323E), thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'or continue with',
                      style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 12),
                    ),
                  ),
                  const Expanded(child: Divider(color: Color(0xFF2D323E), thickness: 1)),
                ],
              ),
              const SizedBox(height: 24),

              // Biometric & QR Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Color(0xFF2D323E)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showBiometricDialog(context),
                      icon: const Icon(Icons.fingerprint, size: 20, color: Colors.grey),
                      label: const Text('Biometric'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Color(0xFF2D323E)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showQrScannerDialog(context, controller),
                      icon: const Icon(Icons.qr_code_scanner_outlined, size: 20, color: Colors.grey),
                      label: const Text('QR pair'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              GestureDetector(
                onTap: () => _showPairEspDialog(context, controller),
                child: RichText(
                  text: const TextSpan(
                    text: 'New device? ',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                    children: [
                      TextSpan(
                        text: 'Pair your ESP32',
                        style: TextStyle(
                          color: Color(0xFF3B82F6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
