import Flutter
import UIKit
import SnapbugDebugFeedback

public class SnapbugFlutterPlugin: NSObject, FlutterPlugin {

    private var eventSink: FlutterEventSink?
    private var messageListenerRegistered = false

    public static func register(with registrar: FlutterPluginRegistrar) {
        let methodChannel = FlutterMethodChannel(
            name: "io.snapbug.sdk/snapbug",
            binaryMessenger: registrar.messenger()
        )
        let eventChannel = FlutterEventChannel(
            name: "io.snapbug.sdk/snapbug_events",
            binaryMessenger: registrar.messenger()
        )

        let instance = SnapbugFlutterPlugin()
        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        eventChannel.setStreamHandler(instance)
    }

    // MARK: - MethodCallHandler

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "sendMessage":
            guard let args = call.arguments as? [String: Any],
                  let plugin = args["plugin"] as? String,
                  let method = args["method"] as? String,
                  let body = args["body"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "plugin, method, and body are required", details: nil))
                return
            }
            snapbugInstance?.sendPluginMessage(plugin: plugin, method: method, body: body)
            result(nil)

        case "updateServerHost":
            guard let args = call.arguments as? [String: Any],
                  let host = args["host"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "host is required", details: nil))
                return
            }
            snapbugInstance?.updateServerHost(host: host)
            result(nil)

        case "getServerAddress":
            result(snapbugInstance?.serverAddress)

        case "isInitialized":
            result(snapbugInstance != nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Bridge Listeners

    private func registerBridgeListeners() {
        guard !messageListenerRegistered else { return }
        guard let snapbug = snapbugInstance else { return }

        snapbug.addBridgeMessageListener(listener: SnapbugBridgeMessageListenerImpl { [weak self] plugin, method, body in
            DispatchQueue.main.async {
                self?.eventSink?([
                    "type": "message",
                    "plugin": plugin,
                    "method": method,
                    "body": body,
                ])
            }
        })

        snapbug.addBridgeConnectionListener(listener: SnapbugBridgeConnectionListenerImpl { [weak self] in
            DispatchQueue.main.async {
                self?.eventSink?(["type": "connected"])
            }
        })

        messageListenerRegistered = true
    }

    // MARK: - Helpers

    private var snapbugInstance: Snapbug? {
        return Snapbug.companion.instance
    }
}

// MARK: - FlutterStreamHandler

extension SnapbugFlutterPlugin: FlutterStreamHandler {
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        registerBridgeListeners()
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }
}

// MARK: - Bridge Listener Wrappers

/// Wraps a Swift closure into a KMP-compatible SnapbugBridgeMessageListener.
private class SnapbugBridgeMessageListenerImpl: NSObject, SnapbugBridgeMessageListener {
    private let handler: (String, String, String) -> Void

    init(handler: @escaping (String, String, String) -> Void) {
        self.handler = handler
    }

    func onMessageReceived(plugin: String, method: String, body: String) {
        handler(plugin, method, body)
    }
}

/// Wraps a Swift closure into a KMP-compatible SnapbugBridgeConnectionListener.
private class SnapbugBridgeConnectionListenerImpl: NSObject, SnapbugBridgeConnectionListener {
    private let handler: () -> Void

    init(handler: @escaping () -> Void) {
        self.handler = handler
    }

    func onConnected() {
        handler()
    }
}
