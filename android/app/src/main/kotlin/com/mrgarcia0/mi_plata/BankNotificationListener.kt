package com.mrgarcia0.mi_plata

import android.app.Notification
import android.content.ComponentName
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONObject
import java.util.UUID

/**
 * Escucha las notificaciones y guarda el texto de las apps que el usuario
 * eligió.
 *
 * En esta fase todavía no interpreta montos ni crea movimientos: solo
 * recolecta ejemplos reales.
 */
class BankNotificationListener : NotificationListenerService() {

    private val store by lazy { CapturedNotificationStore(applicationContext) }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val packageName = sbn?.packageName ?: return

        // Nunca las de esta misma app.
        if (packageName == applicationContext.packageName) return

        // Solo las apps que el usuario eligió. Las demás se ignoran sin
        // guardar nada, ni siquiera el nombre del paquete.
        val allowed = NotificationPrefs.getAllowedPackages(applicationContext)
        if (!allowed.contains(packageName)) return

        val notification = sbn.notification ?: return

        // Ni las que siguen en curso ni los resúmenes de grupo.
        val flags = notification.flags
        if (flags and Notification.FLAG_ONGOING_EVENT != 0) return
        if (flags and Notification.FLAG_GROUP_SUMMARY != 0) return

        val extras = notification.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()

        // Sin ningún texto no hay nada que recolectar.
        if (title.isNullOrBlank() && text.isNullOrBlank() && bigText.isNullOrBlank()) {
            return
        }

        val entry = JSONObject().apply {
            put("id", UUID.randomUUID().toString())
            put("key", sbn.key)
            put("packageName", packageName)
            put("appLabel", resolveAppLabel(packageName))
            put("title", title)
            put("text", text)
            put("bigText", bigText)
            put("postTime", sbn.postTime)
        }
        store.add(entry)
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        // Si Android suelta el servicio, se pide que lo vuelva a enganchar.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            requestRebind(
                ComponentName(applicationContext, BankNotificationListener::class.java),
            )
        }
    }

    /** Nombre visible de la app que mandó la notificación. */
    private fun resolveAppLabel(packageName: String): String {
        return try {
            val info = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            packageName
        }
    }
}
