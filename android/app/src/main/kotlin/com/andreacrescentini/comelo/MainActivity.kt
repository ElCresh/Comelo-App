package com.andreacrescentini.comelo

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "comelo/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Set by Firebase Test Lab, which runs the pre-launch report of Google Play.
                    "isTestLab" -> result.success(
                        Settings.System.getString(contentResolver, "firebase.test.lab") == "true",
                    )
                    else -> result.notImplemented()
                }
            }
    }
}
