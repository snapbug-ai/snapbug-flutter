## 1.4.0

- Renamed package from `askapp_flutter` to `snapbug_flutter`.
- Added `SnapbugCrashReporter` plugin with automatic capture of Flutter framework errors, uncaught platform errors, and isolate errors.
- Added `SnapbugAnalytics` plugin with `AnalyticsBuilder` for logging events to named analytics tables.
- Added `SnapbugDioInterceptor` with configurable body logging, max body size truncation, and image detection.
- Added `SnapbugNetwork.logRequest()` and `logResponse()` for manual HTTP logging without Dio.
- Added `Snapbug.updateServerHost()` to connect to a custom Desktop host.
- Added `Snapbug.getPlugin<T>()` to retrieve registered plugin instances by type.

## 1.0.0

- Initial release of the Snapbug Flutter SDK.
- `Snapbug.start()` / `Snapbug.stop()` lifecycle management.
- `SnapbugNetwork` plugin for HTTP request/response inspection.
- Plugin architecture with `SnapbugFlutterPlugin` base class.
- Native bridge via method channel (Android and iOS).
