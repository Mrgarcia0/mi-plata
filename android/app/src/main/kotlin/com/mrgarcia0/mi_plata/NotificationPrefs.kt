package com.mrgarcia0.mi_plata

import android.content.Context

/**
 * Guarda la lista de paquetes permitidos en las SharedPreferences privadas de
 * la app.
 *
 * Vive aquí (y no en Flutter) para que el servicio de notificaciones pueda
 * leerla aunque Flutter no esté corriendo: las notificaciones se capturan en
 * segundo plano.
 */
object NotificationPrefs {

    private const val PREFS_NAME = "mi_plata_notifications"
    private const val KEY_ALLOWED_PACKAGES = "allowed_packages"

    /**
     * Los paquetes que el usuario eligió. Si nunca eligió ninguno, devuelve un
     * conjunto vacío: por privacidad, no se lee nada.
     */
    fun getAllowedPackages(context: Context): Set<String> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getStringSet(KEY_ALLOWED_PACKAGES, emptySet()) ?: emptySet()
    }

    /** Reemplaza la lista de paquetes permitidos. */
    fun setAllowedPackages(context: Context, packages: Collection<String>) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        // Se guarda una copia: SharedPreferences no debe quedarse con el set
        // que le pasa quien llama (podría mutarlo después).
        prefs.edit().putStringSet(KEY_ALLOWED_PACKAGES, HashSet(packages)).apply()
    }
}
