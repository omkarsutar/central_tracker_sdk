/* import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CentralTrackerSDK {
  static late final String _packageName;
  static late final String _edgeFunctionUrl;

  /// Initializes the SDK with your app identifier and live Edge Function URL endpoint.
  static void initialize({
    required String packageName,
    required String edgeFunctionUrl,
  }) {
    _packageName = packageName;
    _edgeFunctionUrl = edgeFunctionUrl;
  }

  /// Extracts installation parameters and safely fires them off to your central repository.
  static Future<void> trackInstallation() async {
    // 1. Guard clause: Ensure this tracking sequence only executes on physical Android devices
    if (kIsWeb || !Platform.isAndroid) return;

    // 2. Local persistence safeguard: Prevent duplicate API executions on the same device install lifecycle
    final prefs = await SharedPreferences.getInstance();
    final prefKey = 'sdk_attribution_logged_$_packageName';
    if (prefs.getBool(prefKey) ?? false) return;

    try {
      // 3. Connect to the native Google Play services tracking client
      ReferrerDetails details = await PlayInstallReferrer.installReferrer;
      String? rawReferrer = details.installReferrer;

      if (rawReferrer != null && rawReferrer.isNotEmpty) {
        // 4. Ship the structured configuration payload directly to the dashboard service link
        final response = await http.post(
          Uri.parse(_edgeFunctionUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'package_name': _packageName,
            'referrer_raw': rawReferrer,
            'click_time': details.referrerClickTimestampSeconds,
          }),
        );

        // 5. Explicitly lock tracking state locally on a successful server acknowledgement
        if (response.statusCode == 200) {
          await prefs.setBool(prefKey, true);
        } else {
          print(
            "SDK Server warning: ${response.statusCode} - ${response.body}",
          );
        }
      } else {
        // Treat as direct/organic install event if the string comes back blank from Play Services
        await _sendOrganicFallback();
        await prefs.setBool(prefKey, true);
      }
    } catch (e) {
      print("Central Tracking SDK Pipeline Exception: $e");
    }
  }

  static Future<void> _sendOrganicFallback() async {
    try {
      await http.post(
        Uri.parse(_edgeFunctionUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'package_name': _packageName,
          'referrer_raw':
              'utm_source=organic&utm_medium=direct&utm_campaign=none',
          'click_time': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        }),
      );
    } catch (e) {
      print("Failed to record organic fallback: $e");
    }
  }
}
 */
