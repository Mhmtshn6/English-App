package com.kelimekilit.kelime_kilidi

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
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
                v.setViewVisibility(R.id.w_example, View.GONE)
            } else {
                v.setTextViewText(R.id.w_word, item.en)
                v.setTextViewText(R.id.w_meaning, item.tr)
                v.setTextViewText(R.id.w_example, item.ex)
                v.setViewVisibility(R.id.w_example, if (item.ex.isEmpty()) View.GONE else View.VISIBLE)
            }
            v.setTextViewText(R.id.w_streak, "Seri $streak gün")
            v.setOnClickPendingIntent(R.id.widget_root, open)
            appWidgetManager.updateAppWidget(id, v)
        }
    }
}
