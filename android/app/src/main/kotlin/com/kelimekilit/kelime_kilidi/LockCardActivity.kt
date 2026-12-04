package com.kelimekilit.kelime_kilidi

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.speech.tts.TextToSpeech
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.ImageView
import android.widget.TextView
import java.util.Locale

/**
 * Kilit ekranının üstünde açılan kelime kartı.
 * Telefonun şifresini/kilidini AÇMAZ: kart kapanınca normal kilit ekranı görünür.
 */
class LockCardActivity : Activity() {

    private var item: LockStore.Item? = null
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var revealed = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
        }
        window.statusBarColor = Color.TRANSPARENT
        setContentView(R.layout.lock_card)

        item = LockStore.current(this)
        if (item == null) {
            finish()
            return
        }
        // Gösterilen kelime hemen sıranın sonuna geçer: cevap vermeden kapatsan da
        // bir sonraki açılışta farklı kelime gelir. Cevap verilirse answer() yerini düzeltir.
        if (savedInstanceState == null) LockStore.skip(this, item!!)
        bind()

        tts = TextToSpeech(this) { status ->
            if (status == TextToSpeech.SUCCESS) {
                tts?.language = Locale.US
                tts?.setSpeechRate(0.9f)
                ttsReady = true
            }
        }
    }

    private fun bind() {
        val w = item ?: return
        // Bubu: çalışılmayan günlerde solar (uygulama yüzdeyi yazar).
        val vitality = LockStore.getNum(this, "ghost_vitality", 100).coerceIn(20, 100)
        findViewById<ImageView>(R.id.ghost).alpha = 0.35f + 0.65f * vitality / 100f
        findViewById<TextView>(R.id.title).text =
            if (vitality < 75) "Bubu soluyor · 1 kelime yeter" else "Bi Bak"
        findViewById<TextView>(R.id.level).text = w.lvl
        findViewById<TextView>(R.id.pos).text = w.pos
        findViewById<TextView>(R.id.word).text = w.en
        findViewById<TextView>(R.id.meaning).text = w.tr
        findViewById<TextView>(R.id.example).apply {
            text = if (w.ex.isNotEmpty()) "“${w.ex}”" else ""
            visibility = if (w.ex.isNotEmpty()) View.VISIBLE else View.GONE
        }
        findViewById<TextView>(R.id.exampleTr).text = w.exTr

        val streak = LockStore.getNum(this, "streak", 0)
        val today = LockStore.answeredOnLockToday(this)
        findViewById<TextView>(R.id.footer).text =
            "Seri $streak gün  ·  bugün kilit ekranında $today kelime"

        findViewById<View>(R.id.card).setOnClickListener { reveal() }
        findViewById<Button>(R.id.btnReveal).setOnClickListener { reveal() }
        findViewById<View>(R.id.btnClose).setOnClickListener { finish() }
        findViewById<View>(R.id.btnSkip).setOnClickListener {
            LockStore.skip(this, w)
            finish()
        }
        findViewById<View>(R.id.btnSpeak).setOnClickListener { speak() }
        findViewById<Button>(R.id.btnKnow).setOnClickListener { grade(0) }
        findViewById<Button>(R.id.btnUnsure).setOnClickListener { grade(1) }
        findViewById<Button>(R.id.btnDont).setOnClickListener { grade(2) }
    }

    private fun reveal() {
        if (revealed) return
        revealed = true
        findViewById<View>(R.id.answerBox).visibility = View.VISIBLE
        findViewById<View>(R.id.hint).visibility = View.GONE
        findViewById<View>(R.id.btnReveal).visibility = View.GONE
        findViewById<View>(R.id.gradeRow).visibility = View.VISIBLE
        speak()
    }

    private fun speak() {
        val w = item ?: return
        if (ttsReady) tts?.speak(w.en, TextToSpeech.QUEUE_FLUSH, null, "w")
    }

    private fun grade(g: Int) {
        val w = item ?: return
        LockStore.answer(this, w, g)
        refreshWidgets()
        finish()
    }

    private fun refreshWidgets() {
        val mgr = AppWidgetManager.getInstance(this)
        val ids = mgr.getAppWidgetIds(ComponentName(this, WordWidgetProvider::class.java))
        if (ids.isNotEmpty()) {
            sendBroadcast(
                Intent(this, WordWidgetProvider::class.java)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            )
        }
    }

    override fun onDestroy() {
        tts?.shutdown()
        super.onDestroy()
    }
}
