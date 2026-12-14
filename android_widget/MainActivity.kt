package com.example.bloco_personalizavel

import android.annotation.TargetApi
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Recebe texto de outros apps ("Compartilhar > Noto") e entrega para o Flutter
 * pelo canal noto/share.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pending = sharedText(intent)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noto/share").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "takeSharedText") {
                    result.success(pending)
                    pending = null
                } else if (call.method == "setSecure") {
                    // Com o cofre aberto: sem prints e conteúdo escondido nos apps recentes.
                    if (call.arguments == true) {
                        window.setFlags(
                            WindowManager.LayoutParams.FLAG_SECURE,
                            WindowManager.LayoutParams.FLAG_SECURE,
                        )
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else if (call.method == "pinShortcut") {
                    result.success(
                        Build.VERSION.SDK_INT >= 26 &&
                            pinShortcut(
                                call.argument<String>("id") ?: "",
                                call.argument<String>("title") ?: "",
                            ),
                    )
                } else if (call.method == "popupAllowed") {
                    result.success(NotoPopupService.canDraw(this))
                } else if (call.method == "askPopupPermission") {
                    // Android não pergunta num aviso: abre a tela "Sobrepor a outros apps".
                    runCatching {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName"),
                            ),
                        )
                    }
                    result.success(null)
                } else if (call.method == "openPopup") {
                    val ok = NotoPopupService.canDraw(this)
                    if (ok) {
                        val start = Intent(this, NotoPopupService::class.java)
                            .setAction(NotoPopupService.ACTION_OPEN)
                            .putExtra("id", call.argument<String>("id") ?: "")
                            .putExtra("title", call.argument<String>("title") ?: "")
                            .putExtra("body", call.argument<String>("body") ?: "")
                            .putExtra("bg", (call.argument<Number>("bg") ?: 0xFFFFFFFF).toInt())
                            .putExtra("fg", (call.argument<Number>("fg") ?: 0xFF000000).toInt())
                            .putExtra("accent", (call.argument<Number>("accent") ?: 0xFF7C3AED).toInt())
                            // Estilo da nota no popup (4.5.4): papel de parede,
                            // escurecimento, e fontes do título e do corpo.
                            .putExtra("wallpaper", call.argument<String>("wallpaper"))
                            .putExtra("wallpaperDarkness", (call.argument<Number>("wallpaperDarkness") ?: 0.38).toDouble())
                            .putExtra("fontTitle", call.argument<String>("fontTitle"))
                            .putExtra("fontBody", call.argument<String>("fontBody"))
                            // Cantos, borda e sombra da skin da nota (ou da
                            // do app, se a nota não tiver uma): o serviço
                            // desenha o cartão com eles.
                            .putExtra("skinRadius", (call.argument<Number>("skinRadius") ?: 1.0).toDouble())
                            .putExtra("skinBorder", (call.argument<Number>("skinBorder") ?: 1.0).toDouble())
                            .putExtra("skinHardShadow", call.argument<Boolean>("skinHardShadow") ?: false)
                            // Quadros da cena animada da skin (a nota popup
                            // se mexe como no editor) e a duração do ciclo.
                            .putStringArrayListExtra(
                                "frames",
                                ArrayList(call.argument<List<String>>("frames") ?: emptyList()),
                            )
                            .putExtra("sceneSeconds", (call.argument<Number>("sceneSeconds") ?: 14.0).toDouble())
                        startPopupService(start)
                        if (call.argument<Boolean>("leave") == true) moveTaskToBack(true)
                    }
                    result.success(ok)
                } else if (call.method == "takePopupEdits") {
                    result.success(NotoPopupService.takeEdits(this))
                } else if (call.method == "openPopupIds") {
                    result.success(NotoPopupService.openIds(this))
                } else if (call.method == "refreshPopup") {
                    if (NotoPopupService.canDraw(this)) {
                        startPopupService(
                            Intent(this, NotoPopupService::class.java)
                                .setAction(NotoPopupService.ACTION_REFRESH)
                                .putExtra("id", call.argument<String>("id") ?: "")
                                .putExtra("title", call.argument<String>("title") ?: "")
                                .putExtra("body", call.argument<String>("body") ?: "")
                                .putExtra("skinRadius", (call.argument<Number>("skinRadius") ?: 1.0).toDouble())
                                .putExtra("skinBorder", (call.argument<Number>("skinBorder") ?: 1.0).toDouble())
                                .putExtra("skinHardShadow", call.argument<Boolean>("skinHardShadow") ?: false),
                        )
                    }
                    result.success(null)
                } else if (call.method == "closePopup") {
                    startPopupService(
                        Intent(this, NotoPopupService::class.java)
                            .setAction(NotoPopupService.ACTION_CLOSE)
                            .putExtra("id", call.argument<String>("id")),
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    private fun startPopupService(intent: Intent) {
        try {
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent) else startService(intent)
        } catch (e: Exception) {
            // Sem permissão para o serviço: a nota continua no app.
        }
    }

    /** Ícone de uma nota na tela inicial; abre como o widget (noto://abrir?id=). */
    @TargetApi(26)
    private fun pinShortcut(id: String, title: String): Boolean {
        if (id.isEmpty()) return false
        return try {
            val manager = getSystemService(ShortcutManager::class.java) ?: return false
            if (!manager.isRequestPinShortcutSupported) return false
            val open = Intent(
                "es.antonborri.home_widget.action.LAUNCH",
                Uri.parse("noto://abrir?id=" + Uri.encode(id)),
                this,
                MainActivity::class.java,
            )
            val label = title.ifBlank { "Nota" }
            val info = ShortcutInfo.Builder(this, "nota-$id")
                .setShortLabel(label.take(24))
                .setLongLabel(label.take(60))
                .setIcon(Icon.createWithResource(this, R.mipmap.ic_launcher))
                .setIntent(open)
                .build()
            manager.requestPinShortcut(info, null)
        } catch (e: Exception) {
            false
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val shared = sharedText(intent) ?: return
        setIntent(intent)
        pending = shared
        channel?.invokeMethod("sharedText", null)
    }

    private fun sharedText(source: Intent?): Map<String, String>? {
        val received: Intent = source ?: return null
        if (received.action != Intent.ACTION_SEND) return null
        val type: String = received.type ?: return null
        if (!type.startsWith("text/")) return null
        // Texto direto ou um arquivo de texto (.txt, .md) compartilhado.
        val stream: Uri? = if (Build.VERSION.SDK_INT >= 33) {
            received.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            received.getParcelableExtra(Intent.EXTRA_STREAM)
        }
        val text: String = received.getStringExtra(Intent.EXTRA_TEXT)
            ?: stream?.let { readText(it) }
            ?: return null
        val subject: String = received.getStringExtra(Intent.EXTRA_SUBJECT)
            ?: stream?.let { fileTitle(it) }
            ?: ""
        // Evita abrir a mesma nota de novo se o app for recriado.
        received.action = Intent.ACTION_MAIN
        return mapOf("text" to text, "subject" to subject)
    }

    private fun readText(uri: Uri): String? = try {
        contentResolver.openInputStream(uri)?.use { input ->
            // Limite de 2 MB para não travar com arquivos enormes.
            input.readBytes().take(2_000_000).toByteArray().toString(Charsets.UTF_8)
        }
    } catch (e: Exception) {
        null
    }

    private fun fileTitle(uri: Uri): String? = try {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor ->
                if (cursor.moveToFirst()) {
                    cursor.getString(0)?.replace(Regex("\\.(txt|md|markdown)$", RegexOption.IGNORE_CASE), "")
                } else {
                    null
                }
            }
    } catch (e: Exception) {
        null
    }
}
