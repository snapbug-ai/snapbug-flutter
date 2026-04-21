import 'dart:async';
import 'snapbug_plugin.dart';
import 'platform/snapbug_method_channel.dart';
import 'plugins/analytics/snapbug_analytics.dart';

/// Main entry point for the Snapbug Flutter SDK.
///
/// Usage:
/// ```dart
/// await Snapbug.start(plugins: [
///   SnapbugNetwork(),
///   SnapbugAnalytics(),
///   SnapbugCrashReporter(),
/// ]);
/// ```
class Snapbug {
  Snapbug._();

  static Snapbug? _instance;
  static final List<SnapbugFlutterPlugin> _plugins = [];
  static StreamSubscription? _eventSubscription;

  /// Returns the singleton instance, or null if not started.
  static Snapbug? get instance => _instance;

  /// Starts the Snapbug SDK with the given plugins.
  ///
  /// The native Snapbug SDK must already be initialized via `startSnapbug()`
  /// in your Android Application class or iOS AppDelegate.
  /// This method connects the Dart plugins to the native bridge.
  static Future<void> start({
    List<SnapbugFlutterPlugin> plugins = const [],
  }) async {
    _instance = Snapbug._();
    _plugins.clear();
    _plugins.addAll(plugins);

    _eventSubscription?.cancel();
    _eventSubscription = SnapbugMethodChannel.events.listen(_onEvent);
  }

  /// Stops the SDK and cleans up resources.
  static void stop() {
    _eventSubscription?.cancel();
    _eventSubscription = null;
    _plugins.clear();
    _instance = null;
  }

  /// Sends a plugin message to the Snapbug Desktop server.
  static Future<void> sendMessage({
    required String plugin,
    required String method,
    required String body,
  }) {
    return SnapbugMethodChannel.sendMessage(
      plugin: plugin,
      method: method,
      body: body,
    );
  }

  /// Updates the server host and triggers reconnection.
  static Future<void> updateServerHost(String host) {
    return SnapbugMethodChannel.updateServerHost(host);
  }

  /// Returns the [SnapbugAnalytics] builder for the given analytics table.
  static AnalyticsBuilder analytics(String analyticsTableId) {
    return AnalyticsBuilder(analyticsTableId);
  }

  /// Returns a plugin instance by type.
  static T? getPlugin<T extends SnapbugFlutterPlugin>() {
    for (final plugin in _plugins) {
      if (plugin is T) return plugin;
    }
    return null;
  }

  static void _onEvent(Map<String, dynamic> event) {
    final type = event['type'] as String?;

    switch (type) {
      case 'connected':
        for (final plugin in _plugins) {
          plugin.onConnected();
        }
        break;

      case 'message':
        final pluginId = event['plugin'] as String?;
        final method = event['method'] as String?;
        final body = event['body'] as String?;
        if (pluginId != null && method != null && body != null) {
          for (final plugin in _plugins) {
            if (plugin.pluginId == pluginId) {
              plugin.onMessageReceived(method, body);
            }
          }
        }
        break;
    }
  }
}
