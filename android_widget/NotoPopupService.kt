package com.example.bloco_personalizavel

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.text.Editable
import android.text.InputType
import android.text.TextWatcher
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.view.inputmethod.InputMethodManager
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import org.json.JSONObject
import kotlin.math.abs

/**
 * Notas popup: janelinhas flutuantes por cima de qualquer app, editáveis ali
 * mesmo. O que é escrito fica guardado em "noto_popup" (edits) e o Flutter
 * aplica nas notas quando o app volta a abrir (canal noto/share).
 */
class NotoPopupService : Service() {

    private lateinit var wm: WindowManager
    private val popups = LinkedHashMap<String, Popup>()
    private val handler = Handler(Looper.getMainLooper())

    private inner class Popup(
        val id: String,
        var title: String,
        var body: String,
        val bg: Int,
        val fg: Int,
        val accent: Int,
    ) {
        lateinit var root: FrameLayout
        lateinit var card: LinearLayout
        lateinit var bubble: TextView
        lateinit var titleView: EditText
        lateinit var bodyView: EditText
        lateinit var params: WindowManager.LayoutParams
        var minimized = false
        var expanded = false
        var focused = false
        var updating = false
        val saveTask = Runnable { saveEdit(this) }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground()
        if (!canDraw(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        when (intent?.action) {
            ACTION_OPEN -> {
                val id = intent.getStringExtra("id") ?: ""
                if (id.isNotEmpty()) {
                    open(
                        id,
                        intent.getStringExtra("title") ?: "",
                        intent.getStringExtra("body") ?: "",
                        intent.getIntExtra("bg", Color.WHITE),
                        intent.getIntExtra("fg", Color.BLACK),
                        intent.getIntExtra("accent", Color.rgb(124, 58, 237)),
                    )
                }
            }
            ACTION_REFRESH -> {
                val id = intent.getStringExtra("id") ?: ""
                val popup = popups[id]
                if (popup != null && !popup.focused) {
                    setTexts(popup, intent.getStringExtra("title") ?: "", intent.getStringExtra("body") ?: "")
                    remember(popup)
                }
            }
            ACTION_CLOSE -> {
                val id = intent.getStringExtra("id")
                if (id == null) {
                    popups.keys.toList().forEach { close(it) }
                } else {
                    close(id)
                }
            }
            else -> restore()
        }
        if (popups.isEmpty()) {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    override fun onDestroy() {
        popups.values.forEach { flush(it) }
        popups.values.forEach { runCatching { wm.removeView(it.root) } }
        popups.clear()
        super.onDestroy()
    }

    // ---------- janela ----------

    private fun dp(v: Float): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v, resources.displayMetrics).toInt()

    private fun open(id: String, title: String, body: String, bg: Int, fg: Int, accent: Int) {
        popups[id]?.let {
            // Já aberta: só traz de volta e atualiza o texto se não estiver editando.
            if (it.minimized) setMinimized(it, false)
            if (!it.focused) setTexts(it, title, body)
            return
        }
        val popup = Popup(id, title, body, bg, fg, accent)
        build(popup)
        val offset = popups.size * dp(24f)
        popup.params.x = dp(24f) + offset
        popup.params.y = dp(120f) + offset
        popups[id] = popup
        wm.addView(popup.root, popup.params)
        remember(popup)
    }

    private fun restore() {
        val saved = prefs().getString("open", null) ?: return
        val all = runCatching { JSONObject(saved) }.getOrNull() ?: return
        // Pega o texto mais novo que ainda não foi para o app.
        val edits = runCatching { JSONObject(prefs().getString("edits", "{}") ?: "{}") }.getOrNull()
        for (id in all.keys()) {
            if (popups.containsKey(id)) continue
            val o = all.getJSONObject(id)
            val edit = edits?.optJSONObject(id)
            val popup = Popup(
                id,
                edit?.optString("title") ?: o.optString("title"),
                edit?.optString("body") ?: o.optString("body"),
                o.optInt("bg", Color.WHITE),
                o.optInt("fg", Color.BLACK),
                o.optInt("accent", Color.rgb(124, 58, 237)),
            )
            build(popup)
            popup.params.x = o.optInt("x", dp(24f))
            popup.params.y = o.optInt("y", dp(120f))
            popups[id] = popup
            wm.addView(popup.root, popup.params)
            if (o.optBoolean("min", false)) setMinimized(popup, true)
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun build(p: Popup) {
        val type = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
        p.params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE
        }

        val muted = Color.argb(150, Color.red(p.fg), Color.green(p.fg), Color.blue(p.fg))
        p.root = FrameLayout(this)
        // Toque fora da janela: devolve o teclado para o app de baixo.
        p.root.setOnTouchListener { _, e ->
            if (e.action == MotionEvent.ACTION_OUTSIDE) setFocus(p, false)
            false
        }

        p.card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                setColor(p.bg)
                cornerRadius = dp(20f).toFloat()
                setStroke(dp(1f), Color.argb(60, Color.red(p.fg), Color.green(p.fg), Color.blue(p.fg)))
            }
            elevation = dp(10f).toFloat()
            setPadding(dp(4f), dp(4f), dp(4f), dp(10f))
        }

        // Barra de cima: alça para arrastar + botões.
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(12f), dp(4f), dp(2f), 0)
        }
        val grip = TextView(this).apply {
            text = "⠿  Noto"
            setTextColor(muted)
            textSize = 12f
            typeface = Typeface.DEFAULT_BOLD
        }
        bar.addView(grip, LinearLayout.LayoutParams(0, dp(40f), 1f).apply { gravity = Gravity.CENTER_VERTICAL })
        bar.addView(barButton("↗", "Abrir no Noto", p.fg) { openInApp(p) })
        bar.addView(barButton("⤢", "Expandir/recolher", p.fg) { toggleExpanded(p) })
        bar.addView(barButton("–", "Minimizar", p.fg) { setMinimized(p, true) })
        bar.addView(barButton("✕", "Fechar nota popup", p.fg) { close(p.id) })
        dragWith(bar, p)
        dragWith(grip, p)
        p.card.addView(bar)

        p.titleView = EditText(this).apply {
            hint = "Título"
            setText(p.title)
            setTextColor(p.fg)
            setHintTextColor(muted)
            textSize = 18f
            typeface = Typeface.DEFAULT_BOLD
            background = null
            isSingleLine = true
            setPadding(dp(14f), dp(2f), dp(14f), dp(4f))
        }
        p.card.addView(p.titleView)

        p.bodyView = EditText(this).apply {
            hint = "Escreva aqui…"
            setText(toDisplay(p.body))
            setTextColor(p.fg)
            setHintTextColor(muted)
            textSize = 15f
            background = null
            gravity = Gravity.TOP or Gravity.START
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_MULTI_LINE or
                InputType.TYPE_TEXT_FLAG_CAP_SENTENCES
            isVerticalScrollBarEnabled = true
            setPadding(dp(14f), dp(4f), dp(14f), dp(4f))
        }
        // Popup pequeno por padrão (240x140dp): dá para ver o conteúdo e
        // rolar, sem cobrir a tela nem bloquear a navegação. O botão ⤢
        // expande para 230dp de altura; o botão – minimiza para a bolha.
        p.card.addView(p.bodyView, LinearLayout.LayoutParams(dp(240f), dp(140f)))

        // Tocar num campo pede o teclado; tocar no ☐ marca a tarefa.
        val focusOnTouch = View.OnTouchListener { v, e ->
            if (e.action == MotionEvent.ACTION_DOWN) setFocus(p, true)
            if (e.action == MotionEvent.ACTION_UP && v === p.bodyView) {
                if (toggleCheck(p, e)) return@OnTouchListener true
            }
            false
        }
        p.titleView.setOnTouchListener(focusOnTouch)
        p.bodyView.setOnTouchListener(focusOnTouch)

        val watcher = object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun afterTextChanged(s: Editable?) {
                if (p.updating) return
                handler.removeCallbacks(p.saveTask)
                handler.postDelayed(p.saveTask, 500)
            }
        }
        p.titleView.addTextChangedListener(watcher)
        p.bodyView.addTextChangedListener(watcher)

        // Minimizada: uma bolinha com a inicial da nota.
        p.bubble = TextView(this).apply {
            text = initial(p.title)
            gravity = Gravity.CENTER
            textSize = 20f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(if (luminance(p.accent) > .5) Color.BLACK else Color.WHITE)
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(p.accent)
                setStroke(dp(3f), Color.WHITE)
            }
            elevation = dp(8f).toFloat()
            contentDescription = "Nota popup minimizada. Toque para abrir."
            visibility = View.GONE
        }
        dragWith(p.bubble, p) { setMinimized(p, false) }

        p.root.addView(p.card, FrameLayout.LayoutParams(FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT))
        p.root.addView(p.bubble, FrameLayout.LayoutParams(dp(56f), dp(56f)))
        p.root.setPadding(dp(6f), dp(6f), dp(6f), dp(6f))
    }

    private fun barButton(label: String, description: String, fg: Int, onTap: () -> Unit): TextView =
        TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            textSize = 18f
            setTextColor(fg)
            contentDescription = description
            layoutParams = LinearLayout.LayoutParams(dp(44f), dp(40f))
            setOnClickListener { onTap() }
        }

    /** Arrastar pela alça; um toque sem arrastar chama onTap. */
    @SuppressLint("ClickableViewAccessibility")
    private fun dragWith(view: View, p: Popup, onTap: (() -> Unit)? = null) {
        var startX = 0
        var startY = 0
        var touchX = 0f
        var touchY = 0f
        var moved = false
        view.setOnTouchListener { _, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> {
                    startX = p.params.x
                    startY = p.params.y
                    touchX = e.rawX
                    touchY = e.rawY
                    moved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = e.rawX - touchX
                    val dy = e.rawY - touchY
                    if (abs(dx) > dp(6f) || abs(dy) > dp(6f)) moved = true
                    if (moved) {
                        p.params.x = (startX + dx).toInt()
                        p.params.y = (startY + dy).toInt().coerceAtLeast(0)
                        runCatching { wm.updateViewLayout(p.root, p.params) }
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (moved) remember(p) else onTap?.invoke()
                    true
                }
                else -> false
            }
        }
    }

    private fun setFocus(p: Popup, focus: Boolean) {
        if (p.focused == focus) return
        p.focused = focus
        val flag = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
        p.params.flags = if (focus) p.params.flags and flag.inv() else p.params.flags or flag
        runCatching { wm.updateViewLayout(p.root, p.params) }
        if (!focus) {
            val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
            imm.hideSoftInputFromWindow(p.root.windowToken, 0)
            flush(p)
        }
    }

    /** Expande/recolhe o corpo do popup entre 140dp e 230dp de altura. */
    private fun toggleExpanded(p: Popup) {
        p.expanded = !p.expanded
        val height = if (p.expanded) dp(230f) else dp(140f)
        p.bodyView.layoutParams = LinearLayout.LayoutParams(dp(240f), height)
        p.bodyView.requestLayout()
        runCatching { wm.updateViewLayout(p.root, p.params) }
    }

    private fun setMinimized(p: Popup, min: Boolean) {
        if (min) setFocus(p, false)
        p.minimized = min
        p.card.visibility = if (min) View.GONE else View.VISIBLE
        p.bubble.visibility = if (min) View.VISIBLE else View.GONE
        p.bubble.text = initial(p.titleView.text.toString())
        runCatching { wm.updateViewLayout(p.root, p.params) }
        remember(p)
    }

    private fun setTexts(p: Popup, title: String, body: String) {
        p.updating = true
        p.titleView.setText(title)
        p.bodyView.setText(toDisplay(body))
        p.updating = false
        p.title = title
        p.body = body
    }

    private fun close(id: String) {
        val p = popups.remove(id) ?: return
        flush(p)
        runCatching { wm.removeView(p.root) }
        forget(id)
        if (popups.isEmpty()) stopSelf()
    }

    private fun openInApp(p: Popup) {
        flush(p)
        val open = Intent(
            "es.antonborri.home_widget.action.LAUNCH",
            Uri.parse("noto://abrir?id=" + Uri.encode(p.id)),
            this,
            MainActivity::class.java,
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        // A nota passa a ser editada no app; a janela fecha para não haver duas cópias.
        close(p.id)
        startActivity(open)
    }

    // ---------- tarefas: "- [ ] " vira ☐ e "- [x] " vira ☑ ----------

    private fun toDisplay(body: String): String = body.lines().joinToString("\n") { line ->
        val indent = line.takeWhile { it == ' ' || it == '\t' }
        val rest = line.drop(indent.length)
        when {
            rest.startsWith("- [ ] ") -> indent + "☐ " + rest.substring(6)
            rest.startsWith("- [x] ") || rest.startsWith("- [X] ") -> indent + "☑ " + rest.substring(6)
            rest == "- [ ]" -> "$indent☐ "
            rest == "- [x]" || rest == "- [X]" -> "$indent☑ "
            else -> line
        }
    }

    private fun fromDisplay(text: String): String = text.lines().joinToString("\n") { line ->
        val indent = line.takeWhile { it == ' ' || it == '\t' }
        val rest = line.drop(indent.length)
        when {
            rest.startsWith("☐") -> indent + "- [ ] " + rest.drop(1).trimStart()
            rest.startsWith("☑") -> indent + "- [x] " + rest.drop(1).trimStart()
            else -> line
        }
    }

    private fun toggleCheck(p: Popup, e: MotionEvent): Boolean {
        val view = p.bodyView
        val layout = view.layout ?: return false
        val x = e.x - view.totalPaddingLeft + view.scrollX
        val y = e.y - view.totalPaddingTop + view.scrollY
        val line = layout.getLineForVertical(y.toInt())
        val offset = layout.getOffsetForHorizontal(line, x)
        val text = view.text
        var start = offset
        while (start > 0 && text[start - 1] != '\n') start--
        var box = start
        while (box < text.length && (text[box] == ' ' || text[box] == '\t')) box++
        if (box >= text.length) return false
        val ch = text[box]
        if (ch != '☐' && ch != '☑') return false
        if (offset > box + 2) return false
        view.text.replace(box, box + 1, if (ch == '☐') "☑" else "☐")
        return true
    }

    // ---------- salvar ----------

    private fun prefs() = getSharedPreferences("noto_popup", Context.MODE_PRIVATE)

    private fun flush(p: Popup) {
        handler.removeCallbacks(p.saveTask)
        saveEdit(p)
    }

    private fun saveEdit(p: Popup) {
        val title = p.titleView.text.toString()
        val body = fromDisplay(p.bodyView.text.toString())
        if (title == p.title && body == p.body) return
        p.title = title
        p.body = body
        val edits = runCatching { JSONObject(prefs().getString("edits", "{}") ?: "{}") }.getOrElse { JSONObject() }
        edits.put(
            p.id,
            JSONObject().put("title", title).put("body", body).put("at", System.currentTimeMillis()),
        )
        prefs().edit().putString("edits", edits.toString()).apply()
        remember(p)
    }

    private fun remember(p: Popup) {
        val all = runCatching { JSONObject(prefs().getString("open", "{}") ?: "{}") }.getOrElse { JSONObject() }
        all.put(
            p.id,
            JSONObject()
                .put("title", p.title)
                .put("body", p.body)
                .put("bg", p.bg)
                .put("fg", p.fg)
                .put("accent", p.accent)
                .put("x", p.params.x)
                .put("y", p.params.y)
                .put("min", p.minimized),
        )
        prefs().edit().putString("open", all.toString()).apply()
    }

    private fun forget(id: String) {
        val all = runCatching { JSONObject(prefs().getString("open", "{}") ?: "{}") }.getOrElse { JSONObject() }
        all.remove(id)
        prefs().edit().putString("open", all.toString()).apply()
    }

    // ---------- notificação obrigatória do serviço ----------

    private fun goForeground() {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            manager?.createNotificationChannel(
                NotificationChannel(CHANNEL, "Notas popup", NotificationManager.IMPORTANCE_MIN).apply {
                    description = "Aparece enquanto uma nota popup está aberta"
                    setShowBadge(false)
                },
            )
        }
        val closeAll = PendingIntent.getService(
            this,
            1,
            Intent(this, NotoPopupService::class.java).setAction(ACTION_CLOSE),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle("Nota popup aberta")
            .setContentText("Toque em Fechar para tirar as notas da tela")
            .setOngoing(true)
            .addAction(Notification.Action.Builder(null, "Fechar", closeAll).build())
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun initial(title: String): String =
        title.trim().firstOrNull()?.uppercaseChar()?.toString() ?: "✎"

    private fun luminance(c: Int): Double =
        (0.299 * Color.red(c) + 0.587 * Color.green(c) + 0.114 * Color.blue(c)) / 255

    companion object {
        const val ACTION_OPEN = "noto.popup.OPEN"
        const val ACTION_REFRESH = "noto.popup.REFRESH"
        const val ACTION_CLOSE = "noto.popup.CLOSE"
        private const val CHANNEL = "noto_popup"
        private const val NOTIFICATION_ID = 4242

        fun canDraw(context: Context): Boolean =
            Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(context)

        /** Entrega ao Flutter o que foi escrito nas janelas e limpa. */
        fun takeEdits(context: Context): String {
            val prefs = context.getSharedPreferences("noto_popup", Context.MODE_PRIVATE)
            val edits = prefs.getString("edits", "{}") ?: "{}"
            prefs.edit().putString("edits", "{}").apply()
            return edits
        }

        fun openIds(context: Context): List<String> {
            val prefs = context.getSharedPreferences("noto_popup", Context.MODE_PRIVATE)
            val all = runCatching { JSONObject(prefs.getString("open", "{}") ?: "{}") }.getOrNull()
                ?: return emptyList()
            return all.keys().asSequence().toList()
        }
    }
}
