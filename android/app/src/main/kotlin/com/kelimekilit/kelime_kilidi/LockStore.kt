package com.kelimekilit.kelime_kilidi

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Flutter (home_widget) ile paylaşılan veri deposu.
 * - lock_queue   : Flutter'ın hazırladığı sıradaki kelimeler (JSON dizi)
 * - lock_answers : Kilit ekranında verilen cevaplar, Flutter açılınca işlenir
 */
object LockStore {
    private const val PREFS = "HomeWidgetPreferences"
    private const val NATIVE = "KelimeKilidiNative"

    data class Item(val json: JSONObject) {
        val id: String get() = json.optString("id")
        val en: String get() = json.optString("en")
        val tr: String get() = json.optString("tr")
        val pos: String get() = json.optString("pos")
        val lvl: String get() = json.optString("lvl")
        val ex: String get() = json.optString("ex")
        val exTr: String get() = json.optString("exTr")
    }

    fun prefs(c: Context): SharedPreferences = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun native(c: Context): SharedPreferences = c.getSharedPreferences(NATIVE, Context.MODE_PRIVATE)

    /** home_widget sayıları Int ya da Long olarak yazabilir. */
    fun getNum(c: Context, key: String, def: Int): Int {
        val v = prefs(c).all[key]
        return when (v) {
            is Int -> v
            is Long -> v.toInt()
            is String -> v.toIntOrNull() ?: def
            else -> def
        }
    }

    fun queue(c: Context): MutableList<Item> {
        val raw = prefs(c).getString("lock_queue", null) ?: return mutableListOf()
        return try {
            val arr = JSONArray(raw)
            MutableList(arr.length()) { Item(arr.getJSONObject(it)) }
        } catch (e: Exception) {
            mutableListOf()
        }
    }

    fun current(c: Context): Item? = queue(c).firstOrNull()

    /** grade: 0 = biliyorum, 1 = emin değilim, 2 = bilmiyorum */
    fun answer(c: Context, item: Item, grade: Int) {
        val p = prefs(c)
        val answers = try {
            JSONArray(p.getString("lock_answers", "[]"))
        } catch (e: Exception) {
            JSONArray()
        }
        answers.put(
            JSONObject().put("id", item.id).put("g", grade).put("t", System.currentTimeMillis())
        )

        // Flutter açılana kadar kuyruğu basit bir tekrar mantığıyla döndür.
        val q = queue(c)
        q.removeAll { it.id == item.id }
        when (grade) {
            2 -> q.add(minOf(3, q.size), item)
            1 -> q.add(minOf(8, q.size), item)
            else -> if (q.size < 5) q.add(item)
        }
        val arr = JSONArray()
        q.forEach { arr.put(it.json) }

        p.edit()
            .putString("lock_answers", answers.toString())
            .putString("lock_queue", arr.toString())
            .apply()

        val today = dayKey()
        val n = native(c)
        val count = if (n.getString("day", "") == today) n.getInt("count", 0) + 1 else 1
        n.edit().putString("day", today).putInt("count", count).apply()
    }

    fun skip(c: Context, item: Item) {
        val q = queue(c)
        q.removeAll { it.id == item.id }
        q.add(item)
        val arr = JSONArray()
        q.forEach { arr.put(it.json) }
        prefs(c).edit().putString("lock_queue", arr.toString()).apply()
    }

    fun answeredOnLockToday(c: Context): Int {
        val n = native(c)
        return if (n.getString("day", "") == dayKey()) n.getInt("count", 0) else 0
    }

    // ---- Servis ayarları ----
    fun setEnabled(c: Context, on: Boolean) = native(c).edit().putBoolean("enabled", on).apply()
    fun isEnabled(c: Context) = native(c).getBoolean("enabled", false)

    /** "Her N açılışta bir" sayacı. true dönerse kart gösterilir. */
    fun tickScreenOn(c: Context): Boolean {
        val every = getNum(c, "lock_every_n", 1).coerceAtLeast(1)
        val n = native(c)
        val count = n.getInt("screen_on", 0) + 1
        n.edit().putInt("screen_on", count).apply()
        return count % every == 0
    }

    private fun dayKey(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
}
