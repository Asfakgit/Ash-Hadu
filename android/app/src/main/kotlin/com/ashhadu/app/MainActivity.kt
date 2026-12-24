package com.ashhadu.app

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        const val OPEN = "com.ashhadu.app.OPEN"
        const val OPEN_FRIDAY = "com.ashhadu.app.OPEN_FRIDAY"
    }

    private var player: MediaPlayer? = null

    /** As media, so that it can be heard and adjusted with the volume keys. */
    private fun play(name: String) {
        stopPlaying()
        val id = AlertScheduler.soundId(this, name)
        if (id == 0) return
        val media = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build()
        player = MediaPlayer.create(this, id, media, AudioManager.AUDIO_SESSION_ID_GENERATE)
            ?.apply { start() }
    }

    private fun stopPlaying() {
        player?.release()
        player = null
    }

    override fun onStop() {
        stopPlaying()
        super.onStop()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    /** Whether the Friday reminder was just tapped; true only once per tap. */
    private fun takeOpenFriday(): Boolean {
        val fromRecents = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        val tapped = intent.action == OPEN_FRIDAY && !fromRecents
        if (tapped) intent = Intent(Intent.ACTION_MAIN)
        return tapped
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ashhadu/alerts")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        AlertScheduler.replace(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "play" -> {
                        play(call.arguments as String)
                        result.success(null)
                    }
                    "stopPlaying" -> {
                        stopPlaying()
                        result.success(null)
                    }
                    "takeOpenFriday" -> result.success(takeOpenFriday())
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ashhadu/vibration")
            .setMethodCallHandler { call, result ->
                if (call.method == "vibrate") {
                    vibrate((call.arguments as Number).toLong())
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION") // The replacements need newer Android versions.
    private fun vibrate(milliseconds: Long) {
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(
                VibrationEffect.createOneShot(milliseconds, VibrationEffect.DEFAULT_AMPLITUDE),
            )
        } else {
            vibrator.vibrate(milliseconds)
        }
    }
}
