package app.engilify.engilify

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.os.Build
import android.os.IBinder
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.MediaSessionCompat
import android.support.v4.media.session.PlaybackStateCompat
import androidx.core.app.NotificationCompat

/**
 * ميديا سشن + إشعار تشغيل في المقدمة، عشان المشغّل يظهر في كارد الكنترول سنتر
 * وعلى شاشة القفل، والصوت يفضل شغال والشاشة مقفولة.
 *
 * القاعدة: الجلسة موجودة بس وقت التشغيل الفعلي. أول ما التشغيل يقف — أو المستخدم
 * يقفل التطبيق من قايمة التشغيل — الجلسة والإشعار بيتشالوا والتحكم بيرجع لأي
 * تطبيق تاني (سبوتيفاي مثلًا).
 */
class MediaService : Service() {

    companion object {
        const val CHANNEL_ID = "engilify_playback"
        const val NOTIF_ID = 4711
        const val ACTION_CMD = "app.engilify.engilify.MEDIA_CMD"
        const val EXTRA_CMD = "cmd"

        @Volatile
        var active: MediaService? = null

        /** callback للدارت: play / pause / next / prev / seek:<ms> */
        @Volatile
        var onCommand: ((String) -> Unit)? = null

        /** صاحب الـcallback (الأكتيفيتي اللي ظبطه) عشان ما نستخدمش قناة ميتة */
        @Volatile
        var onCommandOwner: Any? = null

        /** تحديث مستني الخدمة تبدأ (startForegroundService غير متزامنة) */
        @Volatile
        var pendingUpdate: ((MediaService) -> Unit)? = null
    }

    private var session: MediaSessionCompat? = null
    private var playing = false
    private var title = ""
    private var subtitle = ""
    private var positionMs = 0L
    private var durationMs = 0L
    private var art: Bitmap? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        active = this
        createChannel()
        // لازم ندخل الفورجراوند فورًا: النظام بيدي ٥ ثواني من startForegroundService
        // وبعدها بيقتل العملية. الإشعار ده مؤقت وبيتبدّل أول ما التشغيل يبدأ.
        goForeground()
        ensureSession()
        pendingUpdate?.let { it(this) }
        pendingUpdate = null
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // أي مسار بيوصل هنا لازم يكون في الفورجراوند قبل أي شغل تاني.
        goForeground()
        val cmd = intent?.getStringExtra(EXTRA_CMD)
        if (cmd == "stop") {
            // زرار الإيقاف في الكارت: نوقف الصوت في الدارت ونقفل الخدمة والإشعار نهائي.
            emit("stop")
            releaseSession()
            return START_NOT_STICKY
        }
        if (cmd != null) emit(cmd)
        return START_NOT_STICKY
    }

    /** المستخدم شال التطبيق من قايمة التشغيل: نقفل الجلسة والإشعار فورًا. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        emit("pause")
        releaseSession()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        if (active === this) active = null
        pendingUpdate = null
        try {
            session?.isActive = false
            session?.release()
        } catch (_: Exception) {
        }
        session = null
        super.onDestroy()
    }

    private fun emit(cmd: String) {
        onCommand?.invoke(cmd)
    }

    private fun ensureSession(): MediaSessionCompat {
        session?.let { return it }
        val s = MediaSessionCompat(this, "EngilifySession")
        s.setCallback(object : MediaSessionCompat.Callback() {
            override fun onPlay() = emit("play")
            override fun onPause() = emit("pause")
            override fun onStop() {
                emit("pause")
                releaseSession()
            }

            override fun onSkipToNext() = emit("next")
            override fun onSkipToPrevious() = emit("prev")
            override fun onSeekTo(pos: Long) = emit("seek:$pos")
        })
        s.isActive = true
        session = s
        return s
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val mgr = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (mgr.getNotificationChannel(CHANNEL_ID) == null) {
            val ch = NotificationChannel(
                CHANNEL_ID,
                "تشغيل الصوت",
                NotificationManager.IMPORTANCE_LOW
            )
            ch.description = "أزرار التشغيل على شاشة القفل والكنترول سنتر"
            ch.setShowBadge(false)
            mgr.createNotificationChannel(ch)
        }
    }

    private fun actionIntent(cmd: String): PendingIntent {
        val i = Intent(this, MediaService::class.java).apply {
            action = ACTION_CMD
            putExtra(EXTRA_CMD, cmd)
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) flags = flags or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getService(this, cmd.hashCode(), i, flags)
    }

    private fun buildNotification(): Notification {
        val open = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) piFlags = piFlags or PendingIntent.FLAG_IMMUTABLE
        val contentPi = PendingIntent.getActivity(this, 0, open, piFlags)

        val playPauseIcon =
            if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
        val playPauseLabel = if (playing) "إيقاف مؤقت" else "تشغيل"
        val playPauseCmd = if (playing) "pause" else "play"

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(if (title.isEmpty()) "Engilify" else title)
            .setContentText(subtitle)
            .setLargeIcon(art)
            .setContentIntent(contentPi)
            .setOnlyAlertOnce(true)
            .setOngoing(playing)
            .setShowWhen(false)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .addAction(android.R.drawable.ic_media_previous, "السابق", actionIntent("prev"))
            .addAction(playPauseIcon, playPauseLabel, actionIntent(playPauseCmd))
            .addAction(android.R.drawable.ic_media_next, "التالي", actionIntent("next"))
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "إيقاف", actionIntent("stop"))

        val s = session
        if (s != null) {
            builder.setStyle(
                androidx.media.app.NotificationCompat.MediaStyle()
                    .setMediaSession(s.sessionToken)
                    .setShowActionsInCompactView(1, 2, 3)
            )
        }
        return builder.build()
    }

    private fun pushNotification() = goForeground()

    /** بيدخل الخدمة الفورجراوند بإشعار (مؤقت أو حقيقي). آمن يتنادى أكتر من مرة. */
    private fun goForeground() {
        try {
            val n = buildNotification()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIF_ID,
                    n,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(NOTIF_ID, n)
            }
        } catch (_: Exception) {
            // لو الإشعار نفسه فشل، مش بنسيب استثناء يطلع من الخدمة.
        }
    }

    private fun pushSessionState() {
        val s = session ?: return
        s.setMetadata(
            MediaMetadataCompat.Builder()
                .putString(MediaMetadataCompat.METADATA_KEY_TITLE, title)
                .putString(MediaMetadataCompat.METADATA_KEY_ARTIST, subtitle)
                .putLong(MediaMetadataCompat.METADATA_KEY_DURATION, durationMs)
                .apply { art?.let { putBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART, it) } }
                .apply { art?.let { putBitmap(MediaMetadataCompat.METADATA_KEY_ART, it) } }
                .build()
        )
        val actions = PlaybackStateCompat.ACTION_PLAY or
            PlaybackStateCompat.ACTION_PAUSE or
            PlaybackStateCompat.ACTION_PLAY_PAUSE or
            PlaybackStateCompat.ACTION_SKIP_TO_NEXT or
            PlaybackStateCompat.ACTION_SKIP_TO_PREVIOUS or
            PlaybackStateCompat.ACTION_SEEK_TO or
            PlaybackStateCompat.ACTION_STOP
        s.setPlaybackState(
            PlaybackStateCompat.Builder()
                .setActions(actions)
                .setState(
                    if (playing) PlaybackStateCompat.STATE_PLAYING else PlaybackStateCompat.STATE_PAUSED,
                    positionMs,
                    if (playing) 1f else 0f
                )
                .build()
        )
    }

    /**
     * يحدّث الإشعار والجلسة. لو isPlaying=false معناها التشغيل وقف، فبنقفل الجلسة
     * ونشيل الإشعار بدل ما نفضل ماسكين الميديا سشن.
     */
    fun update(
        newTitle: String,
        newSubtitle: String,
        isPlaying: Boolean,
        posMs: Long,
        durMs: Long,
        newArt: Bitmap? = null
    ) {
        if (newArt != null) art = newArt
        title = newTitle
        subtitle = newSubtitle
        playing = isPlaying
        positionMs = posMs
        if (durMs > 0) durationMs = durMs
        if (isPlaying) {
            ensureSession()
            pushSessionState()
            pushNotification()
        } else {
            releaseSession()
        }
    }

    /** متوافقة مع نداء الدارت القديم: تقفل الجلسة والإشعار. */
    fun stopPlayback() = releaseSession()

    /** تقفل الميديا سشن + تشيل الإشعار + توقف الخدمة. */
    private fun releaseSession() {
        playing = false
        pendingUpdate = null
        try {
            session?.isActive = false
            session?.release()
        } catch (_: Exception) {
        }
        session = null
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(NOTIF_ID)
        } catch (_: Exception) {
        }
        if (active === this) active = null
        stopSelf()
    }
}
