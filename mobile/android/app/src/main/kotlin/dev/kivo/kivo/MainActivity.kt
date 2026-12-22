package dev.kivo.kivo

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var payload: String? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("journal", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.kivo/journal")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getString("sealed", null))
                    "replace" -> {
                        val before = call.argument<String>("before")
                        val next = call.argument<String>("next")
                        if (prefs.getString("sealed", null) == before &&
                            prefs.edit().putString("sealed", next).commit()) result.success(null)
                        else result.error("WRITE", "Local save failed", null)
                    }
                    "export", "import" -> {
                        if (pending != null) {
                            result.error("BUSY", "File chooser active", null)
                            return@setMethodCallHandler
                        }
                        val write = call.method == "export"
                        val intent = Intent(if (write) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                        intent.addCategory(Intent.CATEGORY_OPENABLE)
                        intent.type = if (write) "application/octet-stream" else "*/*"
                        if (write) intent.putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                        payload = if (write) call.argument<String>("data") else null
                        pending = result
                        try { startActivityForResult(intent, if (write) 8031 else 8032) }
                        catch (_: Exception) {
                            pending = null
                            payload = null
                            result.error("OPEN", "No file chooser", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != 8031 && requestCode != 8032) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val reply = pending ?: return
        val bytes = payload
        pending = null
        payload = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            reply.success(null)
            return
        }
        Thread {
            try {
                if (requestCode == 8031) {
                    checkNotNull(contentResolver.openOutputStream(uri, "wt")).use {
                        it.write(checkNotNull(bytes).toByteArray())
                    }
                    reply.success(null)
                } else {
                    val buffer = java.io.ByteArrayOutputStream()
                    checkNotNull(contentResolver.openInputStream(uri)).use {
                        val chunk = ByteArray(8192)
                        while (true) {
                            val n = it.read(chunk)
                            if (n < 0) break
                            require(buffer.size() + n <= 5242880)
                            buffer.write(chunk, 0, n)
                        }
                    }
                    reply.success(buffer.toString("UTF-8"))
                }
            } catch (_: Exception) { reply.error("FILE", "File operation failed", null) }
        }.start()
    }
}
