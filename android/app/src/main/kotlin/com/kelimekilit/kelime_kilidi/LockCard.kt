package com.kelimekilit.kelime_kilidi

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.os.Build

/**
 * Kilit ekranı kelime bildirimi.
 *
 * Kapalıyken: İngilizce kelime ve "anlamı için aşağı çek".
 * Aşağı çekip büyütünce: Türkçe anlamı ve altında Bildim / Emin değilim /
 * Bilemedim düğmeleri. Cevap verince bildirimdeki kelime değişir; cevaplar
 * uygulama açılınca aralıklı tekrara işlenir (LockStore.answer).
 *
 * Tam ekran kart ve arka planda sürekli çalışan servis yok: pil dostu.
 */
object LockCard {
    private const val CHANNEL = "lock_word_card"
    private const val NOTIF_ID = 4243

    /** Eski sürümün ön plan servisi bildirimi (güncellemede temizlenir). */
    private const val OLD_NOTIF_ID = 4242

    const val ACTION_ANSWER = "com.kelimekilit.kelime_kilidi.ANSWER"

    fun start(c: Context) {
        LockStore.setEnabled(c, true)
        show(c)
    }

    fun stop(c: Context) {
        LockStore.setEnabled(c, false)
        val nm = c.getSystemService(NotificationManager::class.java)
        nm.cancel(NOTIF_ID)
        nm.cancel(OLD_NOTIF_ID)
    }

    private fun canNotify(c: Context): Boolean =
        Build.VERSION.SDK_INT < 33 ||
            c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED

    /** Bildirimi sıradaki kelimeyle gösterir ya da günceller. */
    fun show(c: Context) {
        if (!LockStore.isEnabled(c) || !canNotify(c)) return
        val nm = c.getSystemService(NotificationManager::class.java)
        nm.cancel(OLD_NOTIF_ID)
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Kilit ekranında kelime", NotificationManager.IMPORTANCE_LOW)
                    .apply {
                        description = "Kilit ekranında bir kelime; büyütünce anlamı ve cevap düğmeleri"
                        setShowBadge(false)
                        lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                        setSound(null, null)
                        enableVibration(false)
                    }
            )
        }

        val open = PendingIntent.getActivity(
            c, 0,
            Intent(c, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, CHANNEL) else Notification.Builder(c)
        b.setSmallIcon(R.drawable.ic_stat_word)
            .setColor(0xFF17337C.toInt())
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_REMINDER)
        try {
            b.setLargeIcon(BitmapFactory.decodeResource(c.resources, R.drawable.bubu))
        } catch (_: Exception) {
        }

        val item = LockStore.current(c)
        if (item == null) {
            b.setContentTitle("Bi Bak")
                .setContentText("Uygulamayı aç, kelimelerin hazırlansın")
        } else {
            val head = if (item.pos.isNotEmpty()) "${item.en}  ·  ${posLabel(item.pos)}" else item.en
            val today = LockStore.answeredOnLockToday(c)
            b.setContentTitle(item.en)
                .setContentText("Anlamı için aşağı çek")
                .setStyle(
                    Notification.BigTextStyle()
                        .setBigContentTitle(head)
                        .bigText(item.tr)
                )
                .setSubText(if (today > 0) "Bugün $today cevap" else "Biliyor musun?")
                .addAction(action(c, item.id, 0, "Bildim"))
                .addAction(action(c, item.id, 1, "Emin değilim"))
                .addAction(action(c, item.id, 2, "Bilemedim"))
        }
        try {
            nm.notify(NOTIF_ID, b.build())
        } catch (_: SecurityException) {
        }
    }

    @Suppress("DEPRECATION")
    private fun action(c: Context, id: String, grade: Int, title: String): Notification.Action {
        val i = Intent(c, AnswerReceiver::class.java)
            .setAction(ACTION_ANSWER)
            .putExtra("id", id)
            .putExtra("g", grade)
        val pi = PendingIntent.getBroadcast(
            c, 100 + grade, i,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return Notification.Action.Builder(0, title, pi).build()
    }

    private fun posLabel(pos: String) = when (pos) {
        "n" -> "isim"
        "v" -> "fiil"
        "adj" -> "sıfat"
        "adv" -> "zarf"
        "phr" -> "deyim"
        else -> pos
    }
}

/** Bildirimdeki Bildim / Emin değilim / Bilemedim düğmeleri. */
class AnswerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != LockCard.ACTION_ANSWER) return
        val id = intent.getStringExtra("id") ?: return
        val grade = intent.getIntExtra("g", -1)
        if (grade !in 0..2) return
        // Bildirim eskiyse (kelime zaten değişmişse) yalnızca tazele.
        val item = LockStore.queue(context).firstOrNull { it.id == id }
        if (item != null) LockStore.answer(context, item, grade)
        LockCard.show(context)
    }
}

/** Telefon yeniden başlayınca / uygulama güncellenince bildirimi geri koy. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (LockStore.isEnabled(context)) LockCard.show(context)
    }
}
