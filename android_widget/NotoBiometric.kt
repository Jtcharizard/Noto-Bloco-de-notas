package com.example.bloco_personalizavel

import android.annotation.TargetApi
import android.app.Activity
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Digital (ou rosto) do próprio Android para abrir o cofre: noto/biometric. */
class NotoBiometric(private val activity: Activity, messenger: BinaryMessenger) {
    init {
        MethodChannel(messenger, "noto/biometric").setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(available())
                "ask" -> if (available()) {
                    ask(call.argument<String>("title") ?: "Noto", result)
                } else {
                    result.success("unavailable")
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun available(): Boolean = try {
        when {
            Build.VERSION.SDK_INT >= 30 ->
                activity.getSystemService(BiometricManager::class.java)
                    ?.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) ==
                    BiometricManager.BIOMETRIC_SUCCESS
            Build.VERSION.SDK_INT == 29 -> {
                @Suppress("DEPRECATION")
                activity.getSystemService(BiometricManager::class.java)?.canAuthenticate() ==
                    BiometricManager.BIOMETRIC_SUCCESS
            }
            Build.VERSION.SDK_INT == 28 ->
                activity.packageManager.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
            else -> false
        }
    } catch (e: Exception) {
        false
    }

    /** Responde "ok", "pin" (a pessoa preferiu a senha) ou "unavailable". */
    @TargetApi(28)
    private fun ask(title: String, result: MethodChannel.Result) {
        var answered = false
        fun answer(value: String) {
            if (answered) return
            answered = true
            result.success(value)
        }
        try {
            val builder = BiometricPrompt.Builder(activity)
                .setTitle(title)
                .setNegativeButton("Usar senha", activity.mainExecutor) { _, _ -> answer("pin") }
            if (Build.VERSION.SDK_INT >= 30) {
                builder.setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
            }
            builder.build().authenticate(
                CancellationSignal(),
                activity.mainExecutor,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(done: BiometricPrompt.AuthenticationResult?) =
                        answer("ok")

                    override fun onAuthenticationError(code: Int, message: CharSequence?) = answer("pin")
                },
            )
        } catch (e: Exception) {
            answer("unavailable")
        }
    }
}
