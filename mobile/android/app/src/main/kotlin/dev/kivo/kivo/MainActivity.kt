package dev.kivo.kivo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("journal", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.kivo/journal")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getString("sealed", null))
                    "save" -> {
                        val data = call.arguments as? String
                        if (data != null && prefs.edit().putString("sealed", data).commit()) {
                            result.success(null)
                        } else {
                            result.error("WRITE", "Local save failed", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
