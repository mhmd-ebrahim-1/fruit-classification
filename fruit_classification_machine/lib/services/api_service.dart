import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:io';
import '../models/machine_state.dart';

/// API Service for communicating with Python backend
class ApiService {
  static const String legacyDefaultBaseUrl = 'http://192.168.1.6:5000';
  late String baseUrl;
  final http.Client _httpClient;

  // Singleton pattern
  static final ApiService _instance = ApiService._internal(http.Client());

  factory ApiService() {
    return _instance;
  }

  ApiService._internal(this._httpClient) {
    // Default base URL - can be changed via setBaseUrl()
    baseUrl = defaultBaseUrl();
  }

  /// Returns a network-aware default URL.
  /// On web, prefer the page host to avoid stale hardcoded LAN IPs.
  static String defaultBaseUrl() {
    if (kIsWeb) {
      final host = Uri.base.host;
      final scheme = Uri.base.scheme.isEmpty ? 'http' : Uri.base.scheme;
      if (host.isNotEmpty) {
        final port = Uri.base.hasPort ? Uri.base.port : 5000;
        return '$scheme://$host:$port';
      }
    }
    return 'http://localhost:5000';
  }

  static const Map<String, String> _arabicDigitMap = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  static String _normalizeDigits(String input) {
    var output = input;
    _arabicDigitMap.forEach((arabic, latin) {
      output = output.replaceAll(arabic, latin);
    });
    return output;
  }

  /// Normalize user-entered base URL.
  ///
  /// Accepts values like:
  /// - 192.168.1.6
  /// - 192.168.1.6:5000
  /// - http://192.168.1.6
  /// and converts them to a canonical URL.
  static String normalizeBaseUrl(String url) {
    final trimmed = _normalizeDigits(url).trim();
    if (trimmed.isEmpty) {
      return defaultBaseUrl();
    }

    final withScheme = trimmed.contains('://') ? trimmed : 'http://$trimmed';
    final parsed = Uri.tryParse(withScheme);

    if (parsed == null || parsed.host.isEmpty) {
      return trimmed;
    }

    final normalized = Uri(
      scheme: parsed.scheme.isEmpty ? 'http' : parsed.scheme,
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : 5000,
    ).toString();

    return normalized.endsWith('/')
        ? normalized.substring(0, normalized.length - 1)
        : normalized;
  }

  /// Test connection and return a detailed message for diagnostics.
  Future<String?> testConnectionError() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/data'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return null;
      }

      return 'Server responded with status ${response.statusCode}';
    } on SocketException {
      return 'Network unreachable. Check Wi-Fi and server IP';
    } on HttpException {
      return 'HTTP error while connecting to server';
    } on FormatException {
      return 'Invalid URL format';
    } on HandshakeException {
      return 'Handshake failed. Use http:// not https://';
    } catch (e) {
      return e.toString();
    }
  }

  /// Set the base URL for API calls
  void setBaseUrl(String url) {
    baseUrl = normalizeBaseUrl(url);
  }

  /// Get current base URL
  String getBaseUrl() {
    return baseUrl;
  }

  /// Get machine state from API
  /// Endpoint: GET /data
  Future<MachineState> getMachineState() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/data'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return MachineState.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load machine state. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error connecting to machine: $e');
    }
  }

  /// Get live camera stream URL
  /// Endpoint: GET /video
  /// Returns the image URL that can be used with Image.network()
  String getCameraStreamUrl() {
    return '$baseUrl/video';
  }

  /// Send control command to machine
  /// Endpoint: POST /control
  /// Body: {
  ///   "speed": 6.0,
  ///   "threshold": 0.2,
  ///   "command": "start" or "stop"
  /// }
  Future<Map<String, dynamic>> sendControlCommand({
    required String command, // "start" or "stop"
    required double speed,
    required double threshold,
  }) async {
    try {
      final body = {'command': command, 'speed': speed, 'threshold': threshold};

      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl/control'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to send control command. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error sending control command: $e');
    }
  }

  /// Start the machine
  Future<Map<String, dynamic>> startMachine({
    required double speed,
    required double threshold,
  }) async {
    return await sendControlCommand(
      command: 'start',
      speed: speed,
      threshold: threshold,
    );
  }

  /// Stop the machine
  Future<Map<String, dynamic>> stopMachine() async {
    return await sendControlCommand(command: 'stop', speed: 0.0, threshold: 0.0);
  }

  /// Update machine parameters
  Future<Map<String, dynamic>> updateParameters({
    required double speed,
    required double threshold,
  }) async {
    return await sendControlCommand(
      command: 'update',
      speed: speed,
      threshold: threshold,
    );
  }

  /// Check if API is reachable (health check)
  Future<bool> isApiReachable() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Test connection with a simple ping
  Future<bool> testConnection() async {
    final error = await testConnectionError();
    return error == null;
  }

  /// Update serial port on the backend
  /// Endpoint: POST /settings/serial-port
  /// Body: {"serialPort": "/dev/ttyACM0"}
  Future<Map<String, dynamic>> updateSerialPort(String port) async {
    try {
      final body = {'serialPort': port};

      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl/settings/serial-port'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to update serial port. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating serial port: $e');
    }
  }

  /// Get current serial port configuration
  /// Endpoint: GET /settings/serial-port
  Future<Map<String, dynamic>> getSerialPortConfig() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/settings/serial-port'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to get serial port config. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error getting serial port config: $e');
    }
  }

  /// Set motor speed immediately
  /// Endpoint: POST /motor/speed
  /// Body: {"speed": 5.5}
  Future<Map<String, dynamic>> setMotorSpeed(double speed) async {
    try {
      final body = {'speed': speed};

      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl/motor/speed'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to set motor speed. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error setting motor speed: $e');
    }
  }
}
