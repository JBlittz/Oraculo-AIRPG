package dev.jblittz.airpg

import android.app.ActivityManager
import android.content.Context
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "airpg/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "storageInfo" -> {
                        val path = call.argument<String>("path") ?: filesDir.absolutePath
                        try {
                            val stat = StatFs(path)
                            result.success(
                                mapOf(
                                    "freeBytes" to stat.availableBytes,
                                    "totalBytes" to stat.totalBytes,
                                ),
                            )
                        } catch (e: IllegalArgumentException) {
                            result.error("storage", e.message, null)
                        }
                    }
                    "memoryInfo" -> {
                        // totalMem = RAM física vista pelo kernel (MemTotal);
                        // não inclui swap/zram ("expansão de RAM").
                        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        val info = ActivityManager.MemoryInfo()
                        am.getMemoryInfo(info)
                        result.success(
                            mapOf(
                                "totalBytes" to info.totalMem,
                                "availableBytes" to info.availMem,
                                "lowMemory" to info.lowMemory,
                            ),
                        )
                    }
                    "excludeFromBackup" -> result.success(null)
                    else -> result.notImplemented()
                }
            }
    }
}
