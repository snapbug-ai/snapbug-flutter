package io.snapbug.sdk.snapbug_flutter_example

import android.app.Activity
import android.app.Application
import android.os.Bundle
import io.snapbug.sdk.SnapbugContext
import io.snapbug.sdk.plugins.analytics.SnapbugAnalytics
import io.snapbug.sdk.plugins.crashreporter.SnapbugCrashReporter
import io.snapbug.sdk.plugins.device.SnapbugDevice
import io.snapbug.sdk.network.core.SnapbugNetwork
import io.snapbug.sdk.plugins.debugfeedback.SnapbugDebugFeedback
import io.snapbug.sdk.debugfeedback.SnapbugDebugFeedbackSdk
import io.snapbug.sdk.debugfeedback.DebugFeedbackConfig
import io.snapbug.sdk.startSnapbug

class SnapbugFlutterExampleApp : Application() {

    override fun onCreate() {
        super.onCreate()

        // Initialize Snapbug SDK
        startSnapbug(SnapbugContext(this)) {
            install(SnapbugAnalytics)
            install(SnapbugNetwork)
            install(SnapbugCrashReporter) {
                catchFatalErrors = true
            }
            install(SnapbugDevice)
            install(SnapbugDebugFeedback)
        }

        // Start the debug feedback FAB overlay.
        // Uses onActivityResumed so the FAB starts reliably on:
        // - cold start (first launch)
        // - warm start (process alive, icon tap brings activity to foreground)
        // - return from overlay permission settings screen
        registerActivityLifecycleCallbacks(object : ActivityLifecycleCallbacks {
            private var sdkInitialized = false

            override fun onActivityResumed(activity: Activity) {
                if (activity !is MainActivity) return

                if (!sdkInitialized) {
                    sdkInitialized = true
                    SnapbugDebugFeedbackSdk.init(
                        activity,
                        DebugFeedbackConfig(
                            enabled = true,
                            screenNameProvider = { "Flutter" },
                            collectTimeline = true,
                            appVersion = "1.0.0",
                        )
                    )
                }
                // Always try to start — SDK internally checks permission
                // and deduplicates if already running
                SnapbugDebugFeedbackSdk.startOverlay(activity)
            }

            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        })
    }
}
