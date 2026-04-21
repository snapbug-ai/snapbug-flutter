import 'dart:convert';

import '../../snapbug.dart';
import '../../snapbug_plugin.dart';
import '../../protocol.dart';

/// Snapbug analytics plugin for Flutter.
///
/// Logs analytics events to the Snapbug Desktop for inspection.
///
/// Usage:
/// ```dart
/// Snapbug.analytics('firebase').logEvents([
///   AnalyticsEvent('purchase', properties: {'amount': '9.99'}),
/// ]);
/// ```
class SnapbugAnalytics extends SnapbugFlutterPlugin {
  @override
  String get pluginId => Protocol.analyticsPlugin;
}

/// Analytics event to log.
class AnalyticsEvent {
  final String eventName;
  final Map<String, String> properties;

  const AnalyticsEvent(this.eventName, {this.properties = const {}});

  Map<String, dynamic> toJson() => {
        'eventName': eventName,
        'properties': properties.entries
            .map((e) => {'name': e.key, 'value': e.value})
            .toList(),
      };
}

/// Builder for sending analytics events to a specific analytics table.
class AnalyticsBuilder {
  final String analyticsTableId;

  const AnalyticsBuilder(this.analyticsTableId);

  /// Logs analytics events to the Snapbug Desktop.
  void logEvents(List<AnalyticsEvent> events) {
    final items = events
        .map((e) => {
              'analyticsTableId': analyticsTableId,
              ...e.toJson(),
            })
        .toList();

    final json = jsonEncode(items);

    Snapbug.sendMessage(
      plugin: Protocol.analyticsPlugin,
      method: Protocol.analyticsAddItems,
      body: json,
    );
  }
}
