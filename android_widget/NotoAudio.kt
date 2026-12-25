package com.example.bloco_personalizavel

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.os.Build
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Grava e toca os áudios das notas (canal noto/audio), sem internet. */
class NotoAudio(private val activity: Activity, messenger: BinaryMessenger) {
    companion object {
        const val PERMISSION_REQUEST = 7418
    }

    private val channel = MethodChannel(messenger, "noto/audio")
    private var recorder: MediaRecorder? = null
    private var recordingPath: String? = null
    private var startedAt = 0L
    private var player: MediaPlayer? = null
    private var playingPath: String? = null
    private var asking: Pair<MethodChannel.Result, String>? = null
    private var focus: AudioFocusRequest? = null

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (e: Exception) {
                result.error("audio", e.message, null)
            }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "record" -> askThenRecord(call.argument<String>("path") ?: "", result)
            "level" -> result.success(recorder?.let { runCatching { it.maxAmplitude }.getOrDefault(0) } ?: 0)
            "stop" -> result.success(stopRecording(keep = true))
            "cancel" -> {
                stopRecording(keep = false)
                result.success(null)
            }
            "play" -> {
                play(call.argument<String>("path") ?: "", call.argument<Number>("at")?.toInt() ?: 0)
                result.success(null)
            }
            "pause" -> {
                player?.takeIf { it.isPlaying }?.pause()
                result.success(null)
            }
            "position" -> result.success(player?.currentPosition ?: 0)
            "stopPlaying" -> {
                val path = call.argument<String>("path")
                if (path == null || path == playingPath) stopPlaying()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun askThenRecord(path: String, result: MethodChannel.Result) {
        val granted = Build.VERSION.SDK_INT < 23 ||
            activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(if (startRecording(path)) "ok" else "failed")
            return
        }
        asking?.first?.success("denied")
        asking = result to path
        activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), PERMISSION_REQUEST)
    }

    /** Resposta do Android ao pedido do microfone. */
    fun onPermission(grants: IntArray) {
        val (result, path) = asking ?: return
        asking = null
        if (grants.isEmpty() || grants[0] != PackageManager.PERMISSION_GRANTED) {
            result.success("denied")
        } else {
            result.success(if (startRecording(path)) "ok" else "failed")
        }
    }

    private fun startRecording(path: String): Boolean {
        stopPlaying()
        stopRecording(keep = false)
        if (path.isEmpty()) return false
        File(path).parentFile?.mkdirs()
        @Suppress("DEPRECATION")
        val fresh = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(activity) else MediaRecorder()
        return try {
            fresh.setAudioSource(MediaRecorder.AudioSource.MIC)
            fresh.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            fresh.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            fresh.setAudioEncodingBitRate(64_000)
            fresh.setAudioSamplingRate(44_100)
            fresh.setOutputFile(path)
            fresh.prepare()
            fresh.start()
            recorder = fresh
            recordingPath = path
            startedAt = SystemClock.elapsedRealtime()
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            true
        } catch (e: Exception) {
            fresh.release()
            File(path).delete()
            false
        }
    }

    /** Duração em ms, ou 0 quando não sobrou gravação que preste. */
    private fun stopRecording(keep: Boolean): Int {
        val current = recorder ?: return 0
        val path = recordingPath
        recorder = null
        recordingPath = null
        activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        var length = (SystemClock.elapsedRealtime() - startedAt).toInt()
        try {
            current.stop()
        } catch (e: RuntimeException) {
            // Parou antes do primeiro som: o arquivo fica inválido.
            length = 0
        }
        current.release()
        if ((!keep || length == 0) && path != null) File(path).delete()
        return if (keep) length else 0
    }

    private fun play(path: String, at: Int) {
        val current = player
        if (current != null && playingPath == path) {
            current.seekTo(at)
            takeFocus()
            current.start()
            return
        }
        stopPlaying()
        val fresh = MediaPlayer()
        try {
            fresh.setAudioAttributes(attributes())
            fresh.setDataSource(path)
            fresh.setOnCompletionListener {
                stopPlaying()
                channel.invokeMethod("finished", path)
            }
            fresh.prepare()
            if (at > 0) fresh.seekTo(at)
            takeFocus()
            fresh.start()
        } catch (e: Exception) {
            fresh.release()
            throw e
        }
        player = fresh
        playingPath = path
    }

    private fun attributes(): AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()

    /** Pausa a música de outro app enquanto o áudio da nota toca. */
    private fun takeFocus() {
        if (Build.VERSION.SDK_INT < 26) return
        val manager = activity.getSystemService(AudioManager::class.java) ?: return
        val request = focus ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
            .setAudioAttributes(attributes())
            .setOnAudioFocusChangeListener { change ->
                val now = player
                if (change < 0 && now != null && now.isPlaying) {
                    now.pause()
                    channel.invokeMethod("paused", playingPath)
                }
            }
            .build()
            .also { focus = it }
        manager.requestAudioFocus(request)
    }

    private fun stopPlaying() {
        player?.release()
        player = null
        playingPath = null
        val request = focus
        if (Build.VERSION.SDK_INT >= 26 && request != null) {
            activity.getSystemService(AudioManager::class.java)?.abandonAudioFocusRequest(request)
        }
        focus = null
    }

    fun dispose() {
        stopRecording(keep = false)
        stopPlaying()
        channel.setMethodCallHandler(null)
    }
}
