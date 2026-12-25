package app.engilify.engilify

import android.content.Intent
import android.graphics.BitmapFactory
import android.net.Uri
import android.provider.Settings
import android.os.Build
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "engilify/media"

    /// قناة التحديث الداخلي: رقم النسخة المثبّتة، وفتح مثبّت أندرويد على APK
    /// نزّلناه في الكاش (ماركو ٢٥/١٢).
    private val installChannelName = "engilify/install"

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

        installChannel(flutterEngine)

        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "start", "update" -> {
                    val wantsPlaying = call.argument<Boolean>("playing") ?: true
                    if (call.method == "update" && MediaService.active == null && !wantsPlaying) {
                        // «update» بحالة إيقاف ممنوع تبدأ الخدمة: startForegroundService من غير
                        // startForeground في ٥ ثواني بيقفل التطبيق.
                        result.success(false)
                        return@setMethodCallHandler
                    }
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
                    if (call.method == "start" || MediaService.active == null) startService()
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

    /// قناة التثبيت: النسخة المثبّتة + فتح المثبّت على الملف اللي نزّلناه.
    private fun installChannel(flutterEngine: FlutterEngine) {
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, installChannelName)
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "installed" -> result.success(installedVersion())
                "install" -> {
                    val path = call.argument<String>("path")
                    result.success(if (path == null) "missing" else installApk(path))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun installedVersion(): Map<String, Any> {
        return try {
            val pm = packageManager
            val info = if (Build.VERSION.SDK_INT >= 33) {
                pm.getPackageInfo(packageName, android.content.pm.PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, 0)
            }
            val code = if (Build.VERSION.SDK_INT >= 28) {
                info.longVersionCode.toInt()
            } else {
                @Suppress("DEPRECATION")
                info.versionCode
            }
            mapOf("version" to (info.versionName ?: ""), "build" to code)
        } catch (e: Exception) {
            mapOf("version" to "", "build" to 0)
        }
    }

    /// بيفتح مثبّت أندرويد على الملف. بيرجع:
    /// started / permission / missing / failed
    private fun installApk(path: String): String {
        return try {
            val f = java.io.File(path)
            if (!f.exists() || f.length() == 0L) return "missing"
            // من أندرويد ٨ لازم إذن «تثبيت تطبيقات من مصادر غير معروفة».
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                !packageManager.canRequestPackageInstalls()
            ) {
                val i = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"))
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(i)
                return "permission"
            }
            val uri = androidx.core.content.FileProvider.getUriForFile(
                this, "$packageName.fileprovider", f)
            val i = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(i)
            "started"
        } catch (e: Exception) {
            "failed"
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // إذن الإشعارات: من غير ممنوح، إشعار التشغيل وأزراره مايظهروش على أندرويد ١٣+
        if (Build.VERSION.SDK_INT >= 33) {
            val granted = checkSelfPermission("android.permission.POST_NOTIFICATIONS") ==
                android.content.pm.PackageManager.PERMISSION_GRANTED
            if (!granted) requestPermissions(arrayOf("android.permission.POST_NOTIFICATIONS"), 4711)
        }
    }

    override fun onDestroy() {
        if (MediaService.onCommandOwner === mediaOwner) {
            MediaService.onCommand = null
            MediaService.onCommandOwner = null
        }
        super.onDestroy()
    }

    private fun startService() {
        val i = Intent(this, MediaService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }
}
