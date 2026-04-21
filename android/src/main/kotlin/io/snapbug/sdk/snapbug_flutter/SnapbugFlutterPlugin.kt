package io.snapbug.sdk.snapbug_flutter

import android.os.Handler
import android.os.Looper
import io.snapbug.sdk.Snapbug
import io.snapbug.sdk.bridge.SnapbugBridgeConnectionListener
import io.snapbug.sdk.bridge.SnapbugBridgeMessageListener
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class SnapbugFlutterPlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private val mainHandler = Handler(Looper.getMainLooper())

    private var eventSink: EventChannel.EventSink? = null

    private val messageListener = SnapbugBridgeMessageListener { plugin, method, body ->
        mainHandler.post {
            eventSink?.success(
                mapOf(
                    "type" to "message",
                    "plugin" to plugin,
                    "method" to method,
                    "body" to body,
                )
            )
        }
    }

    private val connectionListener = SnapbugBridgeConnectionListener {
        mainHandler.post {
            eventSink?.success(mapOf("type" to "connected"))
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL_NAME)
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                registerBridgeListeners()
            }

            override fun onCancel(arguments: Any?) {
                unregisterBridgeListeners()
                eventSink = null
            }
        })
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "sendMessage" -> {
                val plugin = call.argument<String>("plugin")
                val method = call.argument<String>("method")
                val body = call.argument<String>("body")
                if (plugin != null && method != null && body != null) {
                    Snapbug.instance?.sendPluginMessage(plugin, method, body)
                    result.success(null)
                } else {
                    result.error("INVALID_ARGS", "plugin, method, and body are required", null)
                }
            }

            "updateServerHost" -> {
                val host = call.argument<String>("host")
                if (host != null) {
                    Snapbug.instance?.updateServerHost(host)
                    result.success(null)
                } else {
                    result.error("INVALID_ARGS", "host is required", null)
                }
            }

            "getServerAddress" -> {
                result.success(Snapbug.instance?.serverAddress)
            }

            "isInitialized" -> {
                result.success(
                    try {
                        Snapbug.instance != null
                    } catch (_: IllegalStateException) {
                        false
                    }
                )
            }

            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        unregisterBridgeListeners()
        eventSink = null
    }

    private fun registerBridgeListeners() {
        try {
            Snapbug.instance?.addBridgeMessageListener(messageListener)
            Snapbug.instance?.addBridgeConnectionListener(connectionListener)
        } catch (_: IllegalStateException) {
            // Snapbug not initialized yet — listeners will be added when Dart side retries
        }
    }

    private fun unregisterBridgeListeners() {
        try {
            Snapbug.instance?.removeBridgeMessageListener(messageListener)
            Snapbug.instance?.removeBridgeConnectionListener(connectionListener)
        } catch (_: IllegalStateException) {
            // Snapbug not initialized
        }
    }

    companion object {
        private const val CHANNEL_NAME = "io.snapbug.sdk/snapbug"
        private const val EVENT_CHANNEL_NAME = "io.snapbug.sdk/snapbug_events"
    }
}
