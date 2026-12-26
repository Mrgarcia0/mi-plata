package com.mrgarcia0.mi_plata

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Guarda las notificaciones capturadas en un archivo JSON dentro del
 * almacenamiento privado de la app (`filesDir`).
 *
 * Nunca sale del teléfono. Mantiene como máximo [MAX_ENTRIES] entradas: cuando
 * se pasa, va borrando las más viejas. Los métodos están sincronizados porque
 * el servicio de notificaciones puede llamar desde varios hilos.
 */
class CapturedNotificationStore(private val context: Context) {

    private val lock = Any()

    private val file: File
        get() = File(context.filesDir, FILE_NAME)

    /** Todas las entradas, la más reciente primero. */
    fun readAll(): List<JSONObject> = synchronized(lock) {
        val array = readArray()
        val items = ArrayList<JSONObject>(array.length())
        // El archivo guarda de la más vieja a la más nueva; se lee al revés.
        for (i in array.length() - 1 downTo 0) {
            val item = array.optJSONObject(i)
            if (item != null) {
                items.add(item)
            }
        }
        items
    }

    /**
     * Agrega una entrada al final. Devuelve `false` si se descartó por ser un
     * duplicado: misma `key` y mismo `text`.
     */
    fun add(entry: JSONObject): Boolean = synchronized(lock) {
        val array = readArray()
        val key = entry.optString(KEY)
        val text = entry.optString(TEXT)

        for (i in 0 until array.length()) {
            val existing = array.optJSONObject(i) ?: continue
            if (existing.optString(KEY) == key && existing.optString(TEXT) == text) {
                return false
            }
        }

        array.put(entry)
        while (array.length() > MAX_ENTRIES) {
            array.remove(0)
        }
        writeArray(array)
        true
    }

    /** Borra todo lo capturado. */
    fun clear() = synchronized(lock) {
        writeArray(JSONArray())
    }

    private fun readArray(): JSONArray {
        return try {
            val current = file
            if (current.exists()) JSONArray(current.readText()) else JSONArray()
        } catch (_: Exception) {
            // Si el archivo está corrupto, se arranca de cero.
            JSONArray()
        }
    }

    private fun writeArray(array: JSONArray) {
        try {
            file.writeText(array.toString())
        } catch (_: Exception) {
            // Si no se puede escribir, no tumbamos la app.
        }
    }

    companion object {
        /** Máximo de entradas guardadas. */
        const val MAX_ENTRIES = 300

        private const val FILE_NAME = "captured_notifications.json"
        private const val KEY = "key"
        private const val TEXT = "text"
    }
}
