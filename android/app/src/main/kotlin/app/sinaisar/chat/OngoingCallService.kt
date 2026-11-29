package app.sinaisar.chat

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Keeps a call's microphone (and camera) working while the app is in the
 * background: a foreground service with an ongoing "Call in progress"
 * notification. Deliberately not a Telecom call, so the app keeps
 * control of where the sound goes (earpiece, speaker, headphones).
 */
class OngoingCallService : Service() {
    companion object {
        private const val CHANNEL = "calls_ongoing"
        private const val NOTIFICATION_ID = 4711

        // To end the call on the backend if the app is swiped away: the
        // call, the API address and a current access token (kept fresh by
        // the app while the call lasts).
        @Volatile private var endUrl: String? = null
        @Volatile private var token: String? = null

        fun start(
            context: Context, name: String, video: Boolean,
            endUrl: String?, token: String?,
        ) {
            this.endUrl = endUrl
            this.token = token
            val intent = Intent(context, OngoingCallService::class.java)
                .putExtra("name", name)
                .putExtra("video", video)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            endUrl = null
            token = null
            context.stopService(Intent(context, OngoingCallService::class.java))
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val name = intent?.getStringExtra("name").orEmpty()
        val video = intent?.getBooleanExtra("video", false) ?: false
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Ongoing calls", NotificationManager.IMPORTANCE_LOW)
            )
        }
        val open = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(if (name.isEmpty()) "SinaiSar" else name)
            .setContentText(if (video) "Video call in progress" else "Call in progress")
            .setContentIntent(open)
            .setOngoing(true)
            .build()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                // Android 14 refuses a type whose permission isn't granted.
                var types = 0
                if (granted(Manifest.permission.RECORD_AUDIO)) {
                    types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
                }
                if (video && granted(Manifest.permission.CAMERA)) {
                    types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_CAMERA
                }
                if (types == 0) {
                    stopSelf()
                    return START_NOT_STICKY
                }
                startForeground(NOTIFICATION_ID, notification, types)
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            stopSelf()
        }
        return START_NOT_STICKY
    }

    // The app was swiped away mid-call. Without this the process lives on
    // (this service keeps it) with the camera frozen on the other phone and
    // the call still on. Ends it on the backend, then closes everything.
    override fun onTaskRemoved(rootIntent: Intent?) {
        val url = endUrl
        val bearer = token
        if (url != null && bearer != null) {
            val request = Thread {
                try {
                    val connection = java.net.URL(url).openConnection() as java.net.HttpURLConnection
                    connection.requestMethod = "POST"
                    connection.connectTimeout = 2500
                    connection.readTimeout = 2500
                    connection.setRequestProperty("Authorization", "Bearer $bearer")
                    connection.responseCode
                    connection.disconnect()
                } catch (_: Exception) {
                }
            }
            request.start()
            request.join(3000)
        }
        stopForeground(true)
        stopSelf()
        android.os.Process.killProcess(android.os.Process.myPid())
    }

    private fun granted(permission: String) =
        checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
}
