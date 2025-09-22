package com.leapwardkoex.lucid_dreams

import android.service.dreams.DreamService
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugins.GeneratedPluginRegistrant

class ScreensaverService : DreamService() {
    private var flutterView: FlutterView? = null
    private var flutterEngine: FlutterEngine? = null
    override fun onDreamingStarted() {
        super.onDreamingStarted()
        flutterEngine = FlutterEngine(this)

        // Start executing Dart code
        flutterEngine!!.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint.createDefault()
        )

        // Notify Flutter about the app's lifecycle state
        flutterEngine!!.lifecycleChannel.appIsResumed()

        // Create a FlutterView and attach the FlutterEngine to it
        flutterView = FlutterView(this)
        flutterView!!.attachToFlutterEngine(flutterEngine!!)

        // Set the content view to the FlutterView
        setContentView(flutterView)

        // Make the screensaver non-interactive
        isInteractive = false
    }

    override fun onDreamingStopped() {
        super.onDreamingStopped()

        // Notify Flutter about the app's lifecycle state
        flutterEngine?.lifecycleChannel?.appIsPaused()

        // Detach the FlutterEngine from the FlutterView
        flutterView?.detachFromFlutterEngine()

        // Clean up the FlutterEngine
        flutterEngine?.destroy()

        // Nullify references
        flutterView = null
        flutterEngine = null
    }
}
