package app.engilify.engilify

import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Build
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "engilify/media"

    /** علامة صاحب قناة الأوامر، عشان ما نندهش على قناة أكتيفيتي اتقفل. */
    private val mediaOwner = Any()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)

        MediaService.onCommandOwner = mediaOwner
        MediaService.onCommand = { cmd ->
            runOnUiThread {
                try {
                    ch.invokeMethod("cmd", cmd)
                } catch (_: Exception) {
                    // الأكتيفيتي قفلت: مفيش حد يسمع الأمر، مش مشكلة
                }
            }
        }

        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "start", "update" -> {
                    val title = call.argument<String>("title") ?: ""
                    val subtitle = call.argument<String>("subtitle") ?: ""
                    val playing = call.argument<Boolean>("playing") ?: true
                    val pos = (call.argument<Number>("position") ?: 0).toLong()
                    val dur = (call.argument<Number>("duration") ?: 0).toLong()
                    val bmp = call.argument<String>("art")?.let { b64 ->
                        try {
                            val bytes = Base64.decode(b64, Base64.DEFAULT)
                            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                        } catch (e: Exception) {
                            null
                        }
                    }
                    if (call.method == "start") startService() else ensureService()
                    val svc = MediaService.active
                    if (svc != null) {
                        svc.update(title, subtitle, playing, pos, dur, bmp)
                    } else {
                        MediaService.pendingUpdate = { s -> s.update(title, subtitle, playing, pos, dur, bmp) }
                    }
                    result.success(true)
                }
                "stop" -> {
                    MediaService.active?.stopPlayback()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        if (MediaService.onCommandOwner === mediaOwner) {
            MediaService.onCommand = null
            MediaService.onCommandOwner = null
        }
        super.onDestroy()
    }

    private fun ensureService() {
        if (MediaService.active != null) return
        val i = Intent(this, MediaService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }

    private fun startService() {
        val i = Intent(this, MediaService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }
}
