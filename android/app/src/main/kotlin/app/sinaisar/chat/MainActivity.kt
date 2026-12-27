package app.sinaisar.chat

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.app.Activity
import android.net.Uri
import android.content.ContentValues
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import java.io.File
import android.media.SoundPool
import android.media.ToneGenerator
import io.flutter.FlutterInjector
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
    companion object {
        private const val PICK_SYSTEM = 7101
        private const val PICK_FILE = 7102

        /// The newest MainActivity. Normally the only one; see "isLatest".
        @Volatile
        private var latest: java.lang.ref.WeakReference<MainActivity>? = null
    }

    /// The ringtone of an incoming call, while it rings.
    private var ringtone: Ringtone? = null

    /// The picked melody played once on the profile's ringtone screen.
    private var preview: Ringtone? = null

    /// Chat sounds, loaded once each: asset → sound id (0 while loading).
    private var chatSounds: SoundPool? = null
    private val chatSoundIds = mutableMapOf<String, Int>()
    private val chatSoundsReady = mutableSetOf<Int>()

    /// Waits for the system ringtone picker or the file picker.
    private var pickResult: MethodChannel.Result? = null

    /// What is being picked: "call" (the ringtone) or "message" (the
    /// sound of message notifications).
    private var pickKind = "call"

    /// The caller's ringback ("tuut… tuut…") while the other phone rings.
    private var ringback: ToneGenerator? = null

    /// Turns the screen off while the phone is at the ear during a call.
    private var proximity: PowerManager.WakeLock? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        latest = java.lang.ref.WeakReference(this)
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
        // Short chat sounds (sent, received, typing) from the app's assets,
        // as notification sounds: quiet when the phone is on silent or
        // vibrate.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sinai/sounds")
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    playChatSound(call.argument<String>("asset"))
                    result.success(null)
                } else result.notImplemented()
            }
        // What Google Play was given with the install: the site's invite
        // page sends "invite=u/<code>" or "invite=c/<code>"; null if none.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sinai/referrer")
            .setMethodCallHandler { call, result ->
                if (call.method == "get") installReferrer(result) else result.notImplemented()
            }
        // Incoming calls ring with the melody picked in the profile (one of
        // the phone's ringtones, or the user's own file copied into the
        // app), else the phone's ringtone; in a loop, at the ringer's
        // volume (so silent and vibrate modes keep it quiet).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sinai/ringtone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Whether this is the newest MainActivity: an older one
                    // still alive (in another task) leaves calls to it.
                    "isLatest" -> result.success(latest?.get() === this)
                    "start" -> {
                        startRingtone(call.argument<String>("ringtone"))
                        result.success(null)
                    }
                    "preview" -> {
                        startPreview(call.argument<String>("ringtone"), call.argument<String>("kind"))
                        result.success(null)
                    }
                    "stopPreview" -> {
                        stopPreview()
                        result.success(null)
                    }
                    "pickSystem" -> pickSystemRingtone(
                        call.argument<String>("current"),
                        call.argument<String>("title"),
                        call.argument<String>("kind") ?: "call",
                        result,
                    )
                    "pickFile" -> pickAudioFile(call.argument<String>("kind") ?: "call", result)
                    "stop" -> {
                        stopRingtone()
                        result.success(null)
                    }
                    "ringback" -> {
                        startRingback(call.argument<Boolean>("speaker") ?: false)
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

    /// The picked melody (content:// or file://), null for the phone's
    /// own sound.
    private fun pickedUri(value: String?): Uri? =
        if (value != null && (value.startsWith("content://") || value.startsWith("file://"))) {
            Uri.parse(value)
        } else null

    private fun startRingtone(name: String?) {
        stopRingtone()
        val uri = pickedUri(name)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE) ?: return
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

    // Once through, as media (heard even when the ringer is silent).
    private fun startPreview(value: String?, kind: String?) {
        stopPreview()
        val uri = pickedUri(value) ?: RingtoneManager.getDefaultUri(
            if (kind == "message") RingtoneManager.TYPE_NOTIFICATION else RingtoneManager.TYPE_RINGTONE
        ) ?: return
        preview = try {
            RingtoneManager.getRingtone(applicationContext, uri)?.apply {
                audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                play()
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun stopPreview() {
        preview?.stop()
        preview = null
    }

    // The phone's own ringtone (or notification sound) list, as in its
    // sound settings. Answers {uri, title}, or null when closed without a
    // pick.
    private fun pickSystemRingtone(
        current: String?,
        title: String?,
        kind: String,
        result: MethodChannel.Result,
    ) {
        pickResult?.success(null)
        pickResult = result
        pickKind = kind
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
            putExtra(
                RingtoneManager.EXTRA_RINGTONE_TYPE,
                if (kind == "message") RingtoneManager.TYPE_NOTIFICATION else RingtoneManager.TYPE_RINGTONE,
            )
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, false)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            if (title != null) putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, title)
            if (current != null && current.startsWith("content://")) {
                putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, Uri.parse(current))
            }
        }
        try {
            startActivityForResult(intent, PICK_SYSTEM)
        } catch (e: Exception) {
            pickResult = null
            result.success(null)
        }
    }

    // A sound file of the user's own; copied into the app, so it still
    // rings when the original is moved or the permission is gone.
    private fun pickAudioFile(kind: String, result: MethodChannel.Result) {
        pickResult?.success(null)
        pickResult = result
        pickKind = kind
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("audio/*")
        try {
            startActivityForResult(intent, PICK_FILE)
        } catch (e: Exception) {
            pickResult = null
            result.success(null)
        }
    }

    // The message sound of one's own. The system plays notification
    // sounds itself, so it must be able to read the file: from Android 10
    // it goes among the phone's notification sounds (Notifications/S-Kap, the folder named before the app became SKap,
    // no permission needed for the app's own files); before that it stays
    // in the app and the system is let read it.
    private fun copyNotificationSound(source: Uri): Map<String, String>? = try {
        val name = displayName(source, "sound")
        val title = name.substringBeforeLast('.')
        val ext = name.substringAfterLast('.', "").takeIf { it.length in 1..5 } ?: "audio"
        val uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val folder = Environment.DIRECTORY_NOTIFICATIONS + "/S-Kap/"
            val media = MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            // Only one of one's own is kept: the last picked.
            try {
                contentResolver.delete(
                    media, "${MediaStore.MediaColumns.RELATIVE_PATH}=?", arrayOf(folder),
                )
            } catch (e: Exception) {
                // Left from an earlier install: no longer the app's to delete.
            }
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, "SKap $title.$ext")
                put(MediaStore.MediaColumns.MIME_TYPE, contentResolver.getType(source) ?: "audio/*")
                put(MediaStore.MediaColumns.RELATIVE_PATH, folder)
                put(MediaStore.Audio.Media.IS_NOTIFICATION, 1)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val out = contentResolver.insert(media, values) ?: throw IllegalStateException()
            try {
                val copied = contentResolver.openInputStream(source)?.use { input ->
                    contentResolver.openOutputStream(out)?.use { input.copyTo(it) }
                }
                if (copied == null) throw IllegalStateException()
                contentResolver.update(
                    out, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null,
                )
            } catch (e: Exception) {
                contentResolver.delete(out, null, null)
                throw e
            }
            out
        } else {
            val dir = File(filesDir, "sounds").apply { mkdirs() }
            dir.listFiles()?.forEach { it.delete() }
            val file = File(dir, "message_${System.currentTimeMillis()}.$ext")
            contentResolver.openInputStream(source)?.use { input ->
                file.outputStream().use { input.copyTo(it) }
            } ?: throw IllegalStateException()
            FileProvider.getUriForFile(this, "$packageName.sounds", file).also {
                grantUriPermission("com.android.systemui", it, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                grantUriPermission("android", it, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        }
        mapOf("uri" to uri.toString(), "title" to title)
    } catch (e: Exception) {
        null
    }

    private fun playChatSound(asset: String?) {
        if (asset == null) return
        val pool = chatSounds ?: SoundPool.Builder()
            .setMaxStreams(2)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()
            .also { pool ->
                chatSounds = pool
                pool.setOnLoadCompleteListener { p, id, status ->
                    if (status != 0) return@setOnLoadCompleteListener
                    chatSoundsReady.add(id)
                    // The first time a sound is asked for, it plays once loaded.
                    p.play(id, 1f, 1f, 1, 0, 1f)
                }
            }
        val known = chatSoundIds[asset]
        if (known != null) {
            if (known in chatSoundsReady) pool.play(known, 1f, 1f, 1, 0, 1f)
            return
        }
        try {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
            assets.openFd(key).use { chatSoundIds[asset] = pool.load(it, 1) }
        } catch (e: Exception) {
            // Missing or compressed asset: no sound.
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_SYSTEM && requestCode != PICK_FILE) return
        val result = pickResult ?: return
        pickResult = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            result.success(null)
            return
        }
        if (requestCode == PICK_SYSTEM) {
            val uri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
            }
            if (uri == null) {
                result.success(null)
                return
            }
            val title = try {
                RingtoneManager.getRingtone(applicationContext, uri)?.getTitle(applicationContext)
            } catch (e: Exception) {
                null
            }
            result.success(mapOf("uri" to uri.toString(), "title" to (title ?: "")))
            return
        }
        val picked = data.data
        if (picked == null) {
            result.success(null)
            return
        }
        val kind = pickKind
        Thread {
            val copied = if (kind == "message") copyNotificationSound(picked) else copyRingtone(picked)
            runOnUiThread { result.success(copied) }
        }.start()
    }

    private fun displayName(source: Uri, fallback: String): String = try {
        contentResolver.query(
            source, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null,
        )?.use { if (it.moveToFirst()) it.getString(0) else null } ?: fallback
    } catch (e: Exception) {
        fallback
    }

    private fun copyRingtone(source: Uri): Map<String, String>? = try {
        val name = displayName(source, "ringtone")
        val dir = File(filesDir, "ringtones").apply { mkdirs() }
        // Only one file of one's own is kept: the last picked.
        dir.listFiles()?.forEach { it.delete() }
        val ext = name.substringAfterLast('.', "").takeIf { it.length in 1..5 } ?: "audio"
        val out = File(dir, "own_${System.currentTimeMillis()}.$ext")
        val copied = contentResolver.openInputStream(source)?.use { input ->
            out.outputStream().use { input.copyTo(it) }
        }
        if (copied == null) null else mapOf(
            "uri" to Uri.fromFile(out).toString(),
            "title" to name.substringBeforeLast('.'),
        )
    } catch (e: Exception) {
        null
    }

    // The network's usual ringback tone until stopped: at the earpiece on
    // the call's own audio, or loud from the speaker when Speaker is on.
    // A tone already playing doesn't follow the call's route when it
    // changes, so the app starts it again with each press of Speaker; and
    // the call's own stream isn't sure to reach the speaker before the
    // other side answers, so on the speaker it plays as media.
    private fun startRingback(speaker: Boolean) {
        stopRingback()
        val stream = if (speaker) AudioManager.STREAM_MUSIC else AudioManager.STREAM_VOICE_CALL
        ringback = try {
            ToneGenerator(stream, 70).apply {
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
        stopPreview()
        chatSounds?.release()
        chatSounds = null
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
