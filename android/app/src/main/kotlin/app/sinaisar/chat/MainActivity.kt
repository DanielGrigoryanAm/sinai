package app.sinaisar.chat

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.PowerManager
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /// The ringtone of an incoming call, while it rings.
    private var ringtone: Ringtone? = null

    /// The caller's ringback ("tuut… tuut…") while the other phone rings.
    private var ringback: ToneGenerator? = null

    /// Turns the screen off while the phone is at the ear during a call.
    private var proximity: PowerManager.WakeLock? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Opened by answering on the incoming-call screen (maybe on a locked
        // phone): over the lock screen at once, before Flutter even starts.
        if (answeredCall(intent)) overLockScreen(true)
        // Reopened from Recents (or restored after Android killed the app),
        // the activity gets its first intent again: a "Share" handled long
        // ago would show the chat picker once more. Start as a plain launch.
        if (staleShare(intent, savedInstanceState)) {
            intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        }
        super.onCreate(savedInstanceState)
        createMessagesChannel()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (answeredCall(intent)) overLockScreen(true)
    }

    private fun staleShare(intent: Intent?, saved: Bundle?): Boolean {
        val action = intent?.action ?: return false
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) return false
        return saved != null ||
            (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
    }

    private fun answeredCall(intent: Intent?) =
        intent?.action?.endsWith("ACTION_CALL_ACCEPT") == true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // What Google Play was given with the install: the site's invite
        // page sends "invite=u/<code>" or "invite=c/<code>"; null if none.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sinai/referrer")
            .setMethodCallHandler { call, result ->
                if (call.method == "get") installReferrer(result) else result.notImplemented()
            }
        // Incoming calls ring with the phone's own ringtone, in a loop, at
        // the ringer's volume (so silent and vibrate modes keep it quiet).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sinai/ringtone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        startRingtone()
                        result.success(null)
                    }
                    "stop" -> {
                        stopRingtone()
                        result.success(null)
                    }
                    "ringback" -> {
                        startRingback()
                        result.success(null)
                    }
                    "stopRingback" -> {
                        stopRingback()
                        result.success(null)
                    }
                    "ongoingStart" -> {
                        OngoingCallService.start(
                            this,
                            call.argument<String>("name").orEmpty(),
                            call.argument<Boolean>("video") == true,
                            call.argument<String>("endUrl"),
                            call.argument<String>("token"),
                        )
                        result.success(null)
                    }
                    "ongoingStop" -> {
                        OngoingCallService.stop(this)
                        result.success(null)
                    }
                    "overLockScreen" -> {
                        overLockScreen(call.argument<Boolean>("on") == true)
                        result.success(null)
                    }
                    "proximity" -> {
                        setProximity(call.argument<Boolean>("on") == true)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun installReferrer(result: MethodChannel.Result) {
        val client = InstallReferrerClient.newBuilder(applicationContext).build()
        var answered = false
        fun answer(value: String?) {
            if (answered) return
            answered = true
            runOnUiThread { result.success(value) }
            try { client.endConnection() } catch (_: Exception) {}
        }
        try {
            client.startConnection(object : InstallReferrerStateListener {
                override fun onInstallReferrerSetupFinished(code: Int) {
                    answer(
                        if (code == InstallReferrerClient.InstallReferrerResponse.OK) {
                            try { client.installReferrer.installReferrer } catch (_: Exception) { null }
                        } else null
                    )
                }

                override fun onInstallReferrerServiceDisconnected() = answer(null)
            })
        } catch (_: Exception) {
            answer(null)
        }
    }

    private fun startRingtone() {
        stopRingtone()
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE) ?: return
        ringtone = RingtoneManager.getRingtone(applicationContext, uri)?.apply {
            audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) isLooping = true
            play()
        }
    }

    private fun stopRingtone() {
        ringtone?.stop()
        ringtone = null
    }

    // The network's usual ringback tone, on the call's own audio (the
    // earpiece, or the speaker in a video call), until stopped.
    private fun startRingback() {
        stopRingback()
        ringback = try {
            ToneGenerator(AudioManager.STREAM_VOICE_CALL, 70).apply {
                startTone(ToneGenerator.TONE_SUP_RINGTONE)
            }
        } catch (e: RuntimeException) {
            null
        }
    }

    private fun stopRingback() {
        ringback?.stopTone()
        ringback?.release()
        ringback = null
    }

    // During a call the app shows over the lock screen (and wakes it), as
    // phone apps do: answering on a locked phone needs no unlocking, and the
    // app counts as visible, so Android lets it use the microphone.
    @Suppress("DEPRECATION")
    private fun overLockScreen(on: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(on)
            setTurnScreenOn(on)
        } else {
            val flags = android.view.WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                android.view.WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            if (on) window.addFlags(flags) else window.clearFlags(flags)
        }
    }

    private fun setProximity(on: Boolean) {
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (on) {
            if (proximity?.isHeld == true) return
            if (!power.isWakeLockLevelSupported(PowerManager.PROXIMITY_SCREEN_OFF_WAKE_LOCK)) return
            proximity = power.newWakeLock(
                PowerManager.PROXIMITY_SCREEN_OFF_WAKE_LOCK, "sinai:call-proximity"
            ).apply { acquire(4 * 60 * 60 * 1000L) }
        } else {
            proximity?.let { if (it.isHeld) it.release() }
            proximity = null
        }
    }

    override fun onDestroy() {
        OngoingCallService.stop(this)
        stopRingtone()
        stopRingback()
        setProximity(false)
        super.onDestroy()
    }

    // Chat pushes are sent to the "messages" channel (see the manifest and
    // functions/index.js). High importance makes them pop up as heads-up
    // notifications; the fallback channel FCM would use otherwise is silent.
    private fun createMessagesChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val channel = NotificationChannel(
            "messages",
            "Messages",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "New chat messages"
        }
        getSystemService(NotificationManager::class.java)
            .createNotificationChannel(channel)
    }
}
