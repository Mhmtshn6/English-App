package com.kelimekilit.kelime_kilidi

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** Ana ekran widget'ı: yarım saatte bir sıradaki kelimelerden birini gösterir. */
class WordWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val q = LockStore.queue(context)
        val streak = LockStore.getNum(context, "streak", 0)
        val slot = (System.currentTimeMillis() / (30 * 60 * 1000L)).toInt()
        val item = if (q.isEmpty()) null else q[slot % minOf(q.size, 10)]
        // Uygulamada seçilen renk teması
        val field = 0xFF000000.toInt() or LockStore.getNum(context, "widget_field", 0x17337C)
        val accent = 0xFF000000.toInt() or LockStore.getNum(context, "widget_accent", 0x9EE7E3)

        val open = PendingIntent.getActivity(
            context, 1,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        for (id in appWidgetIds) {
            val v = RemoteViews(context.packageName, R.layout.word_widget)
            if (item == null) {
                v.setTextViewText(R.id.w_word, "Bi Bak")
                v.setTextViewText(R.id.w_meaning, "Başlamak için uygulamayı aç")
            } else {
                v.setTextViewText(R.id.w_word, item.en)
                v.setTextViewText(R.id.w_meaning, item.tr)
            }
            // Widget'ta yalnızca kelime ve anlamı; örnek cümle uygulamada.
            v.setViewVisibility(R.id.w_example, View.GONE)
            v.setTextColor(R.id.w_meaning, accent)
            if (Build.VERSION.SDK_INT >= 31) {
                v.setColorStateList(R.id.widget_root, "setBackgroundTintList", ColorStateList.valueOf(field))
            }
            v.setTextViewText(R.id.w_streak, "Seri $streak gün")
            v.setOnClickPendingIntent(R.id.widget_root, open)
            appWidgetManager.updateAppWidget(id, v)
        }
    }
}
