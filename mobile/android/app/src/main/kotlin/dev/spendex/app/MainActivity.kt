package dev.spendex.app

import android.app.Activity
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var reminderReply: MethodChannel.Result? = null
    private var requestedTimes = emptyList<Int>()

    private fun setTimes(times: List<Int>, reply: MethodChannel.Result) {
        try {
            DailyReminder.configure(this, times)
            reply.success(true)
        } catch (_: Exception) {
            reply.error("ALARM", "Could not update reminders", null)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != 601) return
        val reply = reminderReply ?: return
        reminderReply = null
        if (grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED) {
            setTimes(requestedTimes, reply)
        } else reply.success(false)
    }

    private var pending: MethodChannel.Result? = null
    private var payload: String? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("journal", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.spendex/journal")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "times" -> result.success(DailyReminder.load(this))
                    "schedule" -> {
                        val times = call.argument<List<Int>>("times") ?: emptyList()
                        if (reminderReply != null) result.error("BUSY", "Already requesting permission", null)
                        else if (times.isNotEmpty() && android.os.Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                            reminderReply = result
                            requestedTimes = times
                            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),601)
                        } else setTimes(times, result)
                    }
                    "load" -> result.success(prefs.getString("sealed", null))
                    "replace" -> {
                        val before = call.argument<String>("before")
                        val next = call.argument<String>("next")
                        if (prefs.getString("sealed", null) == before &&
                            prefs.edit().putString("sealed", next).commit()) {
                            if (next == null) DailyReminder.configure(this, emptyList())
                            result.success(null)
                        }
                        else result.error("WRITE", "Local save failed", null)
                    }
                    "export", "import", "receipt" -> {
                        if (pending != null) {
                            result.error("BUSY", "File chooser active", null)
                            return@setMethodCallHandler
                        }
                        val write = call.method == "export"
                        val intent = Intent(if (write) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                        intent.addCategory(Intent.CATEGORY_OPENABLE)
                        intent.type = if (write) "application/octet-stream" else if (call.method == "receipt") "image/*" else "*/*"
                        if (write) intent.putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                        payload = if (write) call.argument<String>("data") else null
                        pending = result
                        try { startActivityForResult(intent, if (write) 8031 else if (call.method == "receipt") 8033 else 8032) }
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
        if (requestCode != 8031 && requestCode != 8032 && requestCode != 8033) {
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
                if (requestCode == 8033) {
                    require(uri.scheme == "content")
                    val image = InputImage.fromFilePath(applicationContext, uri)
                    val client = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                    client.process(image).addOnCompleteListener { task ->
                        client.close()
                        if (task.isSuccessful) reply.success(task.result.text.take(5000))
                        else reply.error("READ", "Unable to read receipt", null)
                    }
                } else if (requestCode == 8031) {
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
