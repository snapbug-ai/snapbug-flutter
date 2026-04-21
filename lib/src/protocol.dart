/// Protocol constants matching Protocol.kt in the KMP SDK.
class Protocol {
  Protocol._();

  static const networkPlugin = 'network';
  static const analyticsPlugin = 'Analytics';
  static const crashReporterPlugin = 'CrashReporter';

  // Network methods (FromDevice)
  static const logNetworkCallRequest = 'logNetworkCallRequest';
  static const logNetworkCallResponse = 'logNetworkCallResponse';

  // Analytics methods (FromDevice)
  static const analyticsAddItems = 'AddItems';

  // CrashReporter methods (FromDevice)
  static const reportCrash = 'reportCrash';
}
