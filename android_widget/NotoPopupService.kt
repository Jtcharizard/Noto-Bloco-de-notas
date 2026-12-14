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
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.Rect
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.LayerDrawable
import java.io.File
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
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
import kotlin.math.cos
import kotlin.math.sin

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
        var bg: Int,
        var fg: Int,
        var accent: Int,
        // Estilo da própria nota (4.5.4): papel de parede, escurecimento
        // dele e fontes do título e do corpo. Sem papel de parede, o popup
        // usa só a cor da nota (bg), como antes.
        var wallpaper: String? = null,
        var darkness: Double = 0.38,
        var fontTitle: String? = null,
        var fontBody: String? = null,
        // Cantos, borda e sombra da skin da nota (ou da do app, se a nota
        // não tiver uma): 1.0 = cantos normais, 0.0 = quadrado (pixelada).
        // São `var` porque o app pode mudar a skin com a janela aberta.
        var skinRadius: Double = 1.0,
        var skinBorder: Double = 1.0,
        var skinHardShadow: Boolean = false,
        // Quadros da cena animada da skin (nota popup de verdade se
        // mexendo) e a duração de um ciclo dela, em segundos.
        var frames: List<String> = emptyList(),
        var sceneSeconds: Double = 14.0,
    ) {
        /** Estilo com que o fundo foi montado (skin, cores e foto): se não
         * muda, o fundo animado continua rodando em vez de recomeçar a
         * cada atualização. Cores e foto entram na conta porque antes uma
         * janela já aberta guardava a foto antiga para sempre. */
        val skinSignature: String
            get() = "$bg/$fg/$accent/$wallpaper/$darkness/" +
                "$skinRadius/$skinBorder/$skinHardShadow/" +
                "${frames.size}:${frames.firstOrNull()}:$sceneSeconds"
        var drawnSkin: String? = null

        /** O fundo do cartão se mexe (quadros da cena, foto ou brilhos)? */
        val animated: Boolean
            get() = frames.size >= 2 || wallpaper != null || !skinHardShadow

        lateinit var root: FrameLayout
        lateinit var card: LinearLayout
        lateinit var expandBtn: TextView
        lateinit var bubble: TextView
        lateinit var titleView: EditText
        lateinit var bodyView: EditText
        lateinit var params: WindowManager.LayoutParams
        var minimized = false
        var expanded = false
        // Tamanho do corpo em dp (4.7): muda arrastando a alça do canto.
        var bodyW = 240f
        var bodyH = 140f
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
                        intent.getStringExtra("wallpaper"),
                        intent.getDoubleExtra("wallpaperDarkness", 0.38),
                        intent.getStringExtra("fontTitle"),
                        intent.getStringExtra("fontBody"),
                        // Sem os extras (app antigo), mantém o padrão e
                        // não apaga a skin de uma janela já aberta.
                        if (intent.hasExtra("skinRadius")) intent.getDoubleExtra("skinRadius", 1.0) else null,
                        if (intent.hasExtra("skinBorder")) intent.getDoubleExtra("skinBorder", 1.0) else null,
                        if (intent.hasExtra("skinHardShadow")) intent.getBooleanExtra("skinHardShadow", false) else null,
                        intent.getStringArrayListExtra("frames"),
                        if (intent.hasExtra("sceneSeconds")) intent.getDoubleExtra("sceneSeconds", 14.0) else null,
                    )
                }
            }
            ACTION_REFRESH -> {
                val id = intent.getStringExtra("id") ?: ""
                val popup = popups[id]
                if (popup != null && !popup.focused) {
                    setTexts(popup, intent.getStringExtra("title") ?: "", intent.getStringExtra("body") ?: "")
                    // A skin pode ter mudado no app: atualiza os cantos e
                    // a borda da janela aberta, sem recriar nada.
                    if (intent.hasExtra("skinRadius")) {
                        popup.skinRadius = intent.getDoubleExtra("skinRadius", 1.0)
                        popup.skinBorder = intent.getDoubleExtra("skinBorder", 1.0)
                        popup.skinHardShadow = intent.getBooleanExtra("skinHardShadow", false)
                        applySkin(popup)
                    }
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

    private fun open(
        id: String,
        title: String,
        body: String,
        bg: Int,
        fg: Int,
        accent: Int,
        wallpaper: String? = null,
        darkness: Double = 0.38,
        fontTitle: String? = null,
        fontBody: String? = null,
        skinRadius: Double? = null,
        skinBorder: Double? = null,
        skinHardShadow: Boolean? = null,
        frames: List<String>? = null,
        sceneSeconds: Double? = null,
    ) {
        popups[id]?.let {
            // Já aberta: só traz de volta e atualiza o texto se não estiver editando.
            if (it.minimized) setMinimized(it, false)
            if (!it.focused) setTexts(it, title, body)
            // A cara da nota pode ter mudado no app desde a última vez
            // (skin, cor, foto): atualiza tudo e refaz o fundo.
            it.bg = bg
            it.fg = fg
            it.accent = accent
            it.wallpaper = wallpaper
            it.darkness = darkness
            it.fontTitle = fontTitle
            it.fontBody = fontBody
            if (frames != null) it.frames = frames
            if (sceneSeconds != null) it.sceneSeconds = sceneSeconds
            it.titleView.setTextColor(fg)
            it.bodyView.setTextColor(fg)
            if (skinRadius != null) it.skinRadius = skinRadius
            if (skinBorder != null) it.skinBorder = skinBorder
            if (skinHardShadow != null) it.skinHardShadow = skinHardShadow
            applySkin(it)
            startFrames()
            return
        }
        val popup = Popup(
            id, title, body, bg, fg, accent, wallpaper, darkness, fontTitle, fontBody,
            skinRadius ?: 1.0, skinBorder ?: 1.0, skinHardShadow ?: false,
            frames ?: emptyList(), sceneSeconds ?: 14.0,
        )
        build(popup)
        val offset = popups.size * dp(24f)
        popup.params.x = dp(24f) + offset
        popup.params.y = dp(120f) + offset
        popups[id] = popup
        wm.addView(popup.root, popup.params)
        fitWindow(popup)
        startFrames()
        remember(popup)
    }

    /**
     * Relógio dos quadros. O fundo do cartão se agenda sozinho, mas isso
     * depende de o Android repassar o callback do desenho; este relógio
     * pede um quadro novo ~25 vezes por segundo de qualquer forma, então
     * a nota popup se mexe mesmo se o desenho perder o callback. Só roda
     * enquanto existe janela aberta.
     */
    private val frameTick = object : Runnable {
        override fun run() {
            var wanted = false
            for (p in popups.values) {
                if (p.minimized || !p.animated) continue
                // Pede o quadro pelo cartão e também pelo fundo: se um dos
                // dois caminhos se perder no Android, o outro anima.
                p.card.background?.invalidateSelf()
                p.card.invalidate()
                wanted = true
            }
            if (wanted) handler.postDelayed(this, FRAME_MS)
        }
    }

    private fun startFrames() {
        handler.removeCallbacks(frameTick)
        handler.postDelayed(frameTick, FRAME_MS)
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
                o.optString("wallpaper").takeIf { it.isNotEmpty() },
                o.optDouble("wallpaperDarkness", 0.38),
                o.optString("fontTitle").takeIf { it.isNotEmpty() },
                o.optString("fontBody").takeIf { it.isNotEmpty() },
                // Janela salva sem skin (versão antiga): usa o padrão.
                o.optDouble("skinRadius", 1.0),
                o.optDouble("skinBorder", 1.0),
                o.optBoolean("skinHardShadow", false),
                o.optJSONArray("frames")?.let { list ->
                    (0 until list.length()).map { list.optString(it) }.filter { it.isNotEmpty() }
                } ?: emptyList(),
                o.optDouble("sceneSeconds", 14.0),
            )
            build(popup)
            popup.params.x = o.optInt("x", dp(24f))
            popup.params.y = o.optInt("y", dp(120f))
            popups[id] = popup
            wm.addView(popup.root, popup.params)
            startFrames()
            popup.expanded = o.optBoolean("expanded", false)
            popup.bodyW = o.optDouble("bodyW", 240.0).toFloat()
            popup.bodyH = o.optDouble("bodyH", if (popup.expanded) 230.0 else 140.0).toFloat()
            applyExpandedSize(popup)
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
            // Com papel de parede, o fundo do cartão é a imagem da nota
            // (escurecida como no editor); sem ele, a cor da nota.
            // Cantos e borda seguem a skin da nota.
            background = cardBackground(p)
            // Skin com sombra dura (pixel/brutal): sem elevação suave, só
            // a borda grossa — igual ao card na tela inicial.
            elevation = if (p.skinHardShadow) 0f else dp(10f).toFloat()
            p.drawnSkin = p.skinSignature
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
        // O botão mostra o símbolo do que vai acontecer no próximo
        // toque: ⤢ expande, ⤡ recolhe.
        p.expandBtn = barButton(
            if (p.expanded) "⤡" else "⤢",
            "Expandir/recolher",
            p.fg,
        ) { toggleExpanded(p) }
        bar.addView(p.expandBtn)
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
            // Fonte do título da nota; sem ela, negrito padrão.
            typeface = loadFont(p.fontTitle)?.let { Typeface.create(it, Typeface.BOLD) }
                ?: Typeface.DEFAULT_BOLD
            background = null
            isSingleLine = true
            setPadding(dp(14f), dp(2f), dp(14f), dp(4f))
        }
        p.card.addView(p.titleView, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(TITLE_DP)))

        p.bodyView = EditText(this).apply {
            hint = "Escreva aqui…"
            setText(toDisplay(p.body))
            setTextColor(p.fg)
            setHintTextColor(muted)
            textSize = 15f
            // Fonte do corpo da nota; sem ela, a padrão do Android.
            loadFont(p.fontBody)?.let { typeface = it }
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
        // O corpo ocupa o que sobrar da janela (peso 1): quem manda no
        // tamanho é a janela, e não o conteúdo.
        p.card.addView(p.bodyView, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))

        // Alça no canto de baixo: arrastar muda a largura e a altura.
        val handle = TextView(this).apply {
            text = "◢"
            gravity = Gravity.END or Gravity.BOTTOM
            textSize = 18f
            setTextColor(muted)
            contentDescription = "Arraste para redimensionar a nota"
            setPadding(0, 0, dp(6f), 0)
        }
        resizeWith(handle, p)
        p.card.addView(handle, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(26f)))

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

        p.root.addView(p.card, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT))
        p.root.addView(p.bubble, FrameLayout.LayoutParams(dp(56f), dp(56f)))
        p.root.setPadding(dp(6f), dp(6f), dp(6f), dp(6f))
        sizeWindow(p)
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
        p.bodyH = if (p.expanded) 230f else 140f
        applyExpandedSize(p)
        remember(p)
    }

    /**
     * Aplica o tamanho da nota (4.7.1). Antes o tamanho vinha do conteúdo
     * (WRAP_CONTENT) e não mudava: o fundo do cartão (papel de parede)
     * impõe um tamanho mínimo e o Android não remedia a janela. Agora é
     * o contrário: a janela tem largura e altura exatas em pixels e o
     * conteúdo se estica para caber (MATCH_PARENT + peso no corpo).
     */
    private fun applyExpandedSize(p: Popup) {
        p.expandBtn.text = if (p.expanded) "⤡" else "⤢"
        fitWindow(p)
    }

    /** Calcula o tamanho da janela a partir do tamanho do corpo. */
    private fun sizeWindow(p: Popup) {
        if (p.minimized) {
            p.params.width = dp(68f)
            p.params.height = dp(68f)
        } else {
            p.params.width = dp(p.bodyW + CHROME_W_DP)
            p.params.height = dp(p.bodyH + CHROME_H_DP)
        }
    }

    /** Dá à janela o tamanho novo; se o sistema ignorar, recria a janela. */
    private fun fitWindow(p: Popup) {
        sizeWindow(p)
        runCatching { wm.updateViewLayout(p.root, p.params) }
        p.root.requestLayout()
        val wantW = p.params.width
        val wantH = p.params.height
        p.root.postDelayed({
            if (!popups.containsValue(p)) return@postDelayed
            if (p.params.width != wantW || p.params.height != wantH) return@postDelayed
            if (abs(p.root.width - wantW) > 2 || abs(p.root.height - wantH) > 2) {
                runCatching { wm.removeViewImmediate(p.root) }
                runCatching { wm.addView(p.root, p.params) }
            }
        }, 120)
    }

    /** Alça de redimensionar: arrastar muda largura e altura (com limites). */
    @SuppressLint("ClickableViewAccessibility")
    private fun resizeWith(view: View, p: Popup) {
        var startW = 0f
        var startH = 0f
        var touchX = 0f
        var touchY = 0f
        val density = resources.displayMetrics.density
        view.setOnTouchListener { _, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> {
                    startW = p.bodyW
                    startH = p.bodyH
                    touchX = e.rawX
                    touchY = e.rawY
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val maxW = resources.displayMetrics.widthPixels / density - 40f
                    val maxH = resources.displayMetrics.heightPixels / density * .7f
                    p.bodyW = (startW + (e.rawX - touchX) / density).coerceIn(180f, maxW)
                    p.bodyH = (startH + (e.rawY - touchY) / density).coerceIn(80f, maxH)
                    p.expanded = p.bodyH > 185f
                    applyExpandedSize(p)
                    true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    remember(p)
                    true
                }
                else -> false
            }
        }
    }

    private fun setMinimized(p: Popup, min: Boolean) {
        if (min) setFocus(p, false)
        p.minimized = min
        p.card.visibility = if (min) View.GONE else View.VISIBLE
        p.bubble.visibility = if (min) View.VISIBLE else View.GONE
        if (!min) startFrames()
        p.bubble.text = initial(p.titleView.text.toString())
        fitWindow(p)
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
            // Separador: "---" vira uma linha contínua.
            line.trim() == "---" -> DIVIDER
            else -> line
        }
    }

    private fun fromDisplay(text: String): String = text.lines().joinToString("\n") { line ->
        val indent = line.takeWhile { it == ' ' || it == '\t' }
        val rest = line.drop(indent.length)
        when {
            rest.startsWith("☐") -> indent + "- [ ] " + rest.drop(1).trimStart()
            rest.startsWith("☑") -> indent + "- [x] " + rest.drop(1).trimStart()
            rest.length >= 3 && rest.all { it == '─' } -> "---"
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
                .put("wallpaper", p.wallpaper)
                .put("wallpaperDarkness", p.darkness)
                .put("fontTitle", p.fontTitle)
                .put("fontBody", p.fontBody)
                .put("skinRadius", p.skinRadius)
                .put("skinBorder", p.skinBorder)
                .put("skinHardShadow", p.skinHardShadow)
                .put("frames", org.json.JSONArray(p.frames))
                .put("sceneSeconds", p.sceneSeconds)
                .put("x", p.params.x)
                .put("y", p.params.y)
                .put("min", p.minimized)
                .put("expanded", p.expanded)
                .put("bodyW", p.bodyW.toDouble())
                .put("bodyH", p.bodyH.toDouble()),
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

    // ---------- estilo da nota no popup (4.5.4) ----------

    /** Fonte da nota, lida dos arquivos do app. "serif"/"monospace" são as
     * do Android; as outras tentam o arquivo da fonte (nome.ttf ou
     * nome-Regular.ttf, como no pubspec). Se nada der certo, volta nulo e
     * o popup usa a fonte padrão — nunca quebra por causa da fonte. */
    private fun loadFont(family: String?): Typeface? {
        if (family.isNullOrBlank()) return null
        if (family == "serif") return Typeface.SERIF
        if (family == "monospace") return Typeface.MONOSPACE
        val names = if (family == "Playfair") {
            listOf("PlayfairDisplay.ttf")
        } else {
            listOf("$family.ttf", "$family-Regular.ttf")
        }
        for (name in names) {
            runCatching {
                Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/$name")
            }.getOrNull()?.let { return it }
        }
        return null
    }

    /**
     * Papel de parede do popup que se mexe devagar. A imagem é cortada
     * para a proporção do cartão e desenhada pelo Android com zoom e
     * deslocamento lentos (Ken Burns), sem passar pelo Flutter. Assim a
     * janela flutuante não parece uma foto parada e não gasta com uma
     * segunda tela do Flutter. Foto própria ("file:...") lê o arquivo;
     * os prontos vêm dos assets do app. Se a imagem não abrir, volta nulo
     * e o cartão usa só a cor da nota.
     */
    private fun wallpaperDrawable(
        path: String,
        darkness: Double,
        radius: Float,
        p: Popup,
    ): Drawable? {
        val raw = runCatching {
            val stream = when {
                path.startsWith("file:") -> File(path.removePrefix("file:")).inputStream()
                path.startsWith("/") -> File(path).inputStream()
                else -> assets.open("flutter_assets/$path")
            }
            stream.use { BitmapFactory.decodeStream(it) }
        }.getOrNull() ?: return null
        if (raw.width <= 0 || raw.height <= 0) return null
        // O cartão tem uns 240x220dp: corta o centro para essa proporção
        // e reduz para 720px de largura, para não pesar na memória.
        val targetRatio = 720f / 640f
        val srcRatio = raw.width.toFloat() / raw.height
        val cropW = (if (srcRatio > targetRatio) (raw.height * targetRatio).toInt() else raw.width).coerceAtLeast(1)
        val cropH = (if (srcRatio > targetRatio) raw.height else (raw.width / targetRatio).toInt()).coerceAtLeast(1)
        val cropped = Bitmap.createBitmap(raw, (raw.width - cropW) / 2, (raw.height - cropH) / 2, cropW, cropH)
        val scaled = Bitmap.createScaledBitmap(cropped, 720, 640, true)
        if (cropped != raw) raw.recycle()
        if (scaled != cropped) cropped.recycle()
        val veil = Color.argb((255 * darkness.coerceIn(0.0, 1.0)).toInt(), 0, 0, 0)
        return KenBurnsDrawable(scaled, radius, veil, p)
    }

    /**
     * Fundo animado do cartão: zoom e deslocamento lentos da imagem, com
     * os cantos da skin e o véu de escurecimento por cima. Cada quadro
     * agenda o próximo; quando a janela sai da tela ou é minimizada, o
     * desenho para e não gasta bateria.
     */
    private inner class KenBurnsDrawable(
        private val photo: Bitmap,
        private val radius: Float,
        private val veil: Int,
        private val p: Popup,
    ) : Drawable(), Runnable {
        private val imagePaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        private val veilPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val matrix = Matrix()
        private val clip = Path()
        private val round = RectF()
        private var start = 0L
        private var lastFrame = 0L

        override fun draw(canvas: Canvas) {
            val b = bounds
            if (b.isEmpty) return
            val now = SystemClock.uptimeMillis()
            if (start == 0L) start = now
            val phase = ((now - start) % LOOP_MS).toFloat() / LOOP_MS
            val w = b.width().toFloat()
            val h = b.height().toFloat()
            // O zoom fica entre 1,06 e 1,16; a sobra cobre o deslocamento,
            // então nunca aparece borda vazia no cartão.
            val zoom = 1.06f + .05f * (1f - cos(phase * TWO_PI)) / 2f
            val cover = maxOf(w / photo.width, h / photo.height)
            val scale = cover * zoom
            val drawW = photo.width * scale
            val drawH = photo.height * scale
            val maxX = ((drawW - w) / 2f * .8f).coerceAtLeast(0f)
            val maxY = ((drawH - h) / 2f * .8f).coerceAtLeast(0f)
            val dx = maxX * cos(phase * TWO_PI)
            val dy = maxY * sin(phase * TWO_PI + 1.2f)
            matrix.setScale(scale, scale)
            matrix.postTranslate(b.left + (w - drawW) / 2f + dx, b.top + (h - drawH) / 2f + dy)
            round.set(b.left.toFloat(), b.top.toFloat(), b.right.toFloat(), b.bottom.toFloat())
            clip.reset()
            clip.addRoundRect(round, radius, radius, Path.Direction.CW)
            canvas.save()
            canvas.clipPath(clip)
            canvas.drawBitmap(photo, matrix, imagePaint)
            veilPaint.color = veil
            canvas.drawRect(round, veilPaint)
            canvas.restore()
            drawSkinStroke(canvas, round, radius, p)
            // Próximo quadro: ~25 por segundo, o suficiente para um
            // movimento bem lento sem esquentar o celular.
            if (now - lastFrame >= FRAME_MS - 2) {
                lastFrame = now
                scheduleSelf(this, now + FRAME_MS)
            }
        }

        /** Quadro pedido por [scheduleSelf]: só manda o cartão se redesenhar. */
        override fun run() {
            invalidateSelf()
        }

        override fun setAlpha(alpha: Int) {
            imagePaint.alpha = alpha
            veilPaint.alpha = alpha
        }

        override fun setColorFilter(colorFilter: ColorFilter?) {
            imagePaint.colorFilter = colorFilter
        }

        @Suppress("DEPRECATION")
        override fun getOpacity(): Int = PixelFormat.TRANSLUCENT

        override fun setVisible(visible: Boolean, restart: Boolean): Boolean {
            val changed = super.setVisible(visible, restart)
            if (visible) {
                start = 0L
                lastFrame = 0L
                scheduleSelf(this, SystemClock.uptimeMillis() + 16)
            } else {
                unscheduleSelf(this)
            }
            return changed
        }
    }

    /**
     * Fundo da cena animada da skin: os quadros que o Flutter pintou, em
     * laço, um por cima do outro enquanto o próximo aparece. É assim que
     * a nota popup mostra a mesma animação do editor, sem rodar o Flutter
     * dentro da janela.
     */
    private inner class SceneFramesDrawable(
        private val frames: List<Bitmap>,
        private val radius: Float,
        private val veil: Int,
        private val step: Long,
        private val p: Popup,
    ) : Drawable(), Runnable {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        private val veilPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val clip = Path()
        private val round = RectF()
        private val dst = RectF()
        private var start = 0L
        private var lastFrame = 0L

        /** Um quadro esticado para cobrir o cartão. */
        private fun drawFrame(canvas: Canvas, bmp: Bitmap, b: Rect, w: Float, h: Float, alpha: Int) {
            val cover = maxOf(w / bmp.width, h / bmp.height)
            val drawW = bmp.width * cover
            val drawH = bmp.height * cover
            dst.set(
                b.left + (w - drawW) / 2f,
                b.top + (h - drawH) / 2f,
                b.left + (w + drawW) / 2f,
                b.top + (h + drawH) / 2f,
            )
            paint.alpha = alpha
            canvas.drawBitmap(bmp, null, dst, paint)
        }

        override fun draw(canvas: Canvas) {
            val b = bounds
            if (b.isEmpty) return
            val now = SystemClock.uptimeMillis()
            if (start == 0L) start = now
            val w = b.width().toFloat()
            val h = b.height().toFloat()
            val count = frames.size
            val elapsed = now - start
            val index = ((elapsed / step) % count).toInt()
            val pass = (elapsed % step).toFloat() / step
            round.set(b.left.toFloat(), b.top.toFloat(), b.right.toFloat(), b.bottom.toFloat())
            clip.reset()
            clip.addRoundRect(round, radius, radius, Path.Direction.CW)
            canvas.save()
            canvas.clipPath(clip)
            drawFrame(canvas, frames[index], b, w, h, 255)
            // Passagem suave: o quadro seguinte entra por cima aos poucos.
            if (pass > 0f) drawFrame(canvas, frames[(index + 1) % count], b, w, h, (pass * 255).toInt())
            veilPaint.color = veil
            canvas.drawRect(round, veilPaint)
            canvas.restore()
            drawSkinStroke(canvas, round, radius, p)
            // ~25 quadros por segundo; a troca de imagem é lenta e suave.
            if (now - lastFrame >= FRAME_MS - 2) {
                lastFrame = now
                scheduleSelf(this, now + FRAME_MS)
            }
        }

        override fun run() {
            invalidateSelf()
        }

        override fun setAlpha(alpha: Int) {
            paint.alpha = alpha
            veilPaint.alpha = alpha
        }

        override fun setColorFilter(colorFilter: ColorFilter?) {
            paint.colorFilter = colorFilter
        }

        @Suppress("DEPRECATION")
        override fun getOpacity(): Int = PixelFormat.TRANSLUCENT

        override fun setVisible(visible: Boolean, restart: Boolean): Boolean {
            val changed = super.setVisible(visible, restart)
            if (visible) {
                start = 0L
                lastFrame = 0L
                scheduleSelf(this, SystemClock.uptimeMillis() + 16)
            } else {
                unscheduleSelf(this)
            }
            return changed
        }
    }

    private val TWO_PI = (Math.PI * 2).toFloat()
    private val LOOP_MS = 40000L
    private val FRAME_MS = 40L

    /** Grossura da borda do cartão, pela skin (mínimo 1dp). */
    private fun skinStrokeWidth(p: Popup): Int =
        dp(p.skinBorder.toFloat()).coerceAtLeast(dp(1f))

    /** Fundo do cartão: a foto da nota (Ken Burns) ou os brilhos da skin,
     * com a borda por cima. É o próprio fundo do cartão, sem camada no
     * meio: assim o Android entrega os quadros direto à janela. */
    private fun cardBackground(p: Popup): Drawable {
        val radius = (dp(20f) * p.skinRadius).toFloat()
        if (p.frames.size >= 2) sceneFrames(p, radius)?.let { return it }
        p.wallpaper?.let { path ->
            wallpaperDrawable(path, p.darkness, radius, p)?.let { return it }
        }
        return SkinGlowDrawable(p)
    }

    /** Lê os quadros da cena e monta o fundo animado; nulo se faltar
     * arquivo (aí o cartão cai na foto ou nos brilhos). */
    private fun sceneFrames(p: Popup, radius: Float): Drawable? {
        val bitmaps = p.frames.mapNotNull { path ->
            runCatching {
                val file = File(path)
                if (!file.exists()) null else BitmapFactory.decodeFile(path)
            }.getOrNull()
        }
        if (bitmaps.size < 2) return null
        // O véu já vai meio cozido nas imagens (o mesmo do editor): aqui
        // entra só uma parte do escurecimento da nota.
        val veil = Color.argb(
            (255 * (p.darkness * .5).coerceIn(0.0, 1.0)).toInt(), 0, 0, 0,
        )
        // Um ciclo da cena espalhado pelos quadros, com um mínimo de
        // tempo por quadro para a passagem não ficar nervosa.
        val step = ((p.sceneSeconds * 1000) / bitmaps.size).toLong().coerceAtLeast(320L)
        return SceneFramesDrawable(bitmaps, radius, veil, step, p)
    }

    /** Borda da skin no cartão (a mesma nos dois fundos). */
    private fun drawSkinStroke(canvas: Canvas, bound: RectF, radius: Float, p: Popup) {
        val width = skinStrokeWidth(p).toFloat()
        val inset = RectF(bound)
        inset.inset(width / 2f, width / 2f)
        strokePaint.color = Color.argb(
            60, Color.red(p.fg), Color.green(p.fg), Color.blue(p.fg),
        )
        strokePaint.strokeWidth = width
        canvas.drawRoundRect(inset, radius, radius, strokePaint)
    }

    private val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
    }

    /**
     * Fundo animado do cartão quando a nota não tem papel de parede: dois
     * brilhos suaves (cor de destaque e cor do texto) andam bem devagar
     * por cima da cor da nota, com um zoom leve. Tudo desenhado pelo
     * Android, sem Flutter dentro da janela. Skin de sombra dura
     * (pixel/brutal) fica chapada, porque ali o desenho é reto.
     */
    private inner class SkinGlowDrawable(private val p: Popup) : Drawable(), Runnable {
        private val basePaint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val clip = Path()
        private val round = RectF()
        private var start = 0L
        private var lastFrame = 0L
        private var glowRadius = 0f
        private var accentGlow: RadialGradient? = null
        private var textGlow: RadialGradient? = null

        /** Cor com outra transparência (o brilho precisa sumir na borda). */
        private fun fade(color: Int, alpha: Int): Int =
            Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))

        /** Refaz os degradês só quando o tamanho do cartão muda. */
        private fun prepare(radius: Float) {
            if (radius == glowRadius) return
            glowRadius = radius
            accentGlow = RadialGradient(
                0f, 0f, radius,
                intArrayOf(fade(p.accent, 130), fade(p.accent, 0)),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP,
            )
            textGlow = RadialGradient(
                0f, 0f, radius,
                intArrayOf(fade(p.fg, 55), fade(p.fg, 0)),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP,
            )
        }

        override fun draw(canvas: Canvas) {
            val b = bounds
            if (b.isEmpty) return
            val w = b.width().toFloat()
            val h = b.height().toFloat()
            val radius = (dp(20f) * p.skinRadius).toFloat()
            round.set(b.left.toFloat(), b.top.toFloat(), b.right.toFloat(), b.bottom.toFloat())
            clip.reset()
            clip.addRoundRect(round, radius, radius, Path.Direction.CW)
            canvas.save()
            canvas.clipPath(clip)
            basePaint.color = p.bg
            canvas.drawRect(round, basePaint)
            val now = SystemClock.uptimeMillis()
            if (!p.skinHardShadow) {
                if (start == 0L) start = now
                val phase = ((now - start) % LOOP_MS).toFloat() / LOOP_MS
                val big = maxOf(w, h) * .72f
                prepare(big)
                // Os dois brilhos passeiam em voltas longas e fora de fase,
                // para o fundo nunca repetir o mesmo desenho.
                val ax = w * (.26f + .20f * (1f - cos(phase * TWO_PI)) / 2f)
                val ay = h * (.24f + .18f * (1f - sin(phase * TWO_PI + 1.1f)) / 2f)
                val bx = w * (.78f - .16f * (1f - cos(phase * TWO_PI + 2.2f)) / 2f)
                val by = h * (.80f - .16f * (1f - sin(phase * TWO_PI + .4f)) / 2f)
                val zoom = 1.02f + .10f * (1f - cos(phase * TWO_PI)) / 2f
                canvas.save()
                canvas.translate(b.left + ax, b.top + ay)
                canvas.scale(zoom, zoom)
                glowPaint.shader = accentGlow
                canvas.drawCircle(0f, 0f, big, glowPaint)
                canvas.restore()
                canvas.save()
                canvas.translate(b.left + bx, b.top + by)
                glowPaint.shader = textGlow
                canvas.drawCircle(0f, 0f, big * .85f, glowPaint)
                canvas.restore()
            }
            canvas.restore()
            // A borda vem por cima de tudo, sempre na cor da skin.
            drawSkinStroke(canvas, round, radius, p)
            // ~25 quadros por segundo: lento e sem esquentar o celular.
            if (!p.skinHardShadow && now - lastFrame >= FRAME_MS - 2) {
                lastFrame = now
                scheduleSelf(this, now + FRAME_MS)
            }
        }

        /** Quadro pedido por [scheduleSelf]: só manda o cartão se redesenhar. */
        override fun run() {
            invalidateSelf()
        }

        override fun setAlpha(alpha: Int) {
            basePaint.alpha = alpha
            glowPaint.alpha = alpha
        }

        override fun setColorFilter(colorFilter: ColorFilter?) {
            basePaint.colorFilter = colorFilter
        }

        @Suppress("DEPRECATION")
        override fun getOpacity(): Int = PixelFormat.TRANSLUCENT

        override fun setVisible(visible: Boolean, restart: Boolean): Boolean {
            val changed = super.setVisible(visible, restart)
            if (visible) {
                start = 0L
                lastFrame = 0L
                scheduleSelf(this, SystemClock.uptimeMillis() + 16)
            } else {
                unscheduleSelf(this)
            }
            return changed
        }
    }

    /** Reaplica os cantos, a borda e a sombra da skin num cartão já
     * desenhado (quando a skin muda com a janela aberta). */
    private fun applySkin(p: Popup) {
        // O app manda a skin em toda atualização do popup. Se ela é a
        // mesma, o fundo não é refeito: trocar o desenho reiniciaria o
        // movimento lento a cada atualização e a janela pareceria parada.
        if (p.drawnSkin == p.skinSignature) return
        p.card.background = cardBackground(p)
        p.drawnSkin = p.skinSignature
        p.card.elevation = if (p.skinHardShadow) 0f else dp(10f).toFloat()
    }

    companion object {
        const val ACTION_OPEN = "noto.popup.OPEN"
        const val ACTION_REFRESH = "noto.popup.REFRESH"
        const val ACTION_CLOSE = "noto.popup.CLOSE"
        private const val CHANNEL = "noto_popup"
        private const val NOTIFICATION_ID = 4242
        private const val DIVIDER = "────────────────"

        // Partes fixas da janela, em dp: barra (44) + título (40) + alça (26)
        // + margens do cartão (14) e da janela (12); na largura, 8 + 12.
        private const val TITLE_DP = 40f
        private const val CHROME_H_DP = 136f
        private const val CHROME_W_DP = 20f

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
