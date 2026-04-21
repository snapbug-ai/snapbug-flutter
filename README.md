# snapbug_flutter

[![pub package](https://img.shields.io/pub/v/snapbug_flutter.svg)](https://pub.dev/packages/snapbug_flutter)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.3.0-02569B.svg)](https://flutter.dev)

Snapbug SDK for Flutter — inspect network requests, analytics events, crashes and more in real time using the [Snapbug Desktop](https://snapbug.ai) app.

## Features

- **Network Inspection** — Automatic Dio interceptor logs every HTTP request and response with headers, bodies, timing, and status codes.
- **Analytics** — Forward analytics events (Firebase, Mixpanel, custom) to Snapbug Desktop for live inspection.
- **Crash Reporter** — Capture Flutter framework errors, uncaught Dart exceptions, and isolate errors automatically.

## Installation

```bash
flutter pub add snapbug_flutter
```

Or add manually to `pubspec.yaml`:

```yaml
dependencies:
  snapbug_flutter: ^1.4.0
```

## Quick Start

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:snapbug_flutter/snapbug_flutter.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Snapbug.start(
      plugins: [
        SnapbugNetwork(),
        SnapbugAnalytics(),
        SnapbugCrashReporter(catchFatalErrors: true),
      ],
    );

    runApp(const MyApp());
  }, (error, stack) {
    SnapbugCrashReporter.reportError(error, stack);
  });
}
```

> **Note:** The native Snapbug SDK must be initialized in your Android `Application` class (or iOS `AppDelegate`) before calling `Snapbug.start()`.

## Network Plugin

Add `SnapbugDioInterceptor` to your Dio instance to automatically log all HTTP traffic:

```dart
import 'package:dio/dio.dart';
import 'package:snapbug_flutter/snapbug_flutter.dart';

final dio = Dio();
dio.interceptors.add(SnapbugDioInterceptor());
```

### Configuration

```dart
SnapbugDioInterceptor(
  logBody: true,            // Log request/response bodies (default: true)
  maxBodySize: 512 * 1024,  // Truncate bodies larger than 512 KB (default)
  isImage: (url) => url.endsWith('.png'),  // Custom image detection
)
```

### Manual Logging

For HTTP clients other than Dio, use `SnapbugNetwork` directly:

```dart
final network = Snapbug.getPlugin<SnapbugNetwork>()!;
final callId = network.generateCallId();

network.logRequest(
  callId: callId,
  url: 'https://api.example.com/data',
  method: 'GET',
  headers: {'Authorization': 'Bearer token'},
);

network.logResponse(
  callId: callId,
  durationMs: 120.0,
  statusCode: 200,
  contentType: 'application/json',
  body: '{"ok": true}',
);
```

## Analytics Plugin

Log analytics events to inspect them in Snapbug Desktop:

```dart
Snapbug.analytics('firebase').logEvents([
  AnalyticsEvent('purchase', properties: {
    'product_id': '42',
    'amount': '9.99',
  }),
  AnalyticsEvent('screen_view', properties: {
    'screen': 'ProductDetail',
  }),
]);
```

The first argument to `Snapbug.analytics()` is the analytics table identifier (e.g., `'firebase'`, `'mixpanel'`).

## Crash Reporter Plugin

`SnapbugCrashReporter` captures errors from three sources when `catchFatalErrors: true`:

- **Flutter framework errors** (`FlutterError.onError`)
- **Uncaught platform errors** (`PlatformDispatcher.instance.onError`)
- **Isolate errors** (`Isolate.current.addErrorListener`)

You can also report errors manually:

```dart
try {
  // risky operation
} catch (e, stack) {
  SnapbugCrashReporter.reportError(e, stack);
}
```

## Custom Server Host

By default, the SDK connects to `localhost`. To connect to a different host:

```dart
await Snapbug.updateServerHost('192.168.1.100');
```

## How It Works

```
Flutter App ──(native bridge)──▶ Snapbug Android/iOS SDK ──WebSocket:9023──▶ Snapbug Desktop
```

The Flutter plugin communicates with the native Snapbug SDK via a method channel. The native SDK maintains a WebSocket connection to the Snapbug Desktop app running on your development machine. All inspection data flows in real time.

## Requirements

| Requirement | Version |
|---|---|
| Flutter | >= 3.3.0 |
| Dart SDK | >= 3.5.4 |
| Dio | >= 5.0.0 (for network interceptor) |

## License

```
Copyright 2025 Snapbug

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```
