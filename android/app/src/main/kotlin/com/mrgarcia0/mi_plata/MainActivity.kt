package com.mrgarcia0.mi_plata

import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * Puente entre Flutter y la capa nativa de captura de notificaciones.
 *
 * Todos los métodos atrapan sus errores: si algo falla, se devuelve un valor
 * vacío o un error controlado, pero nunca se tumba la app.
 */
class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "isPermissionGranted" -> result.success(isPermissionGranted())
                    "openPermissionSettings" -> {
                        openPermissionSettings()
                        result.success(null)
                    }
                    "getLaunchableApps" -> result.success(getLaunchableApps())
                    "getAllowedPackages" -> result.success(getAllowedPackages())
                    "setAllowedPackages" -> {
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        setAllowedPackages(packages)
                        result.success(null)
                    }
                    "getCaptured" -> result.success(getCaptured())
                    "clearCaptured" -> {
                        CapturedNotificationStore(applicationContext).clear()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("MI_PLATA_ERROR", error.message, null)
            }
        }
    }

    /** Si la app tiene permiso de acceso a notificaciones. */
    private fun isPermissionGranted(): Boolean {
        val enabled = NotificationManagerCompat.getEnabledListenerPackages(this)
        return enabled.contains(packageName)
    }

    /** Abre el ajuste de Android para conceder el acceso a notificaciones. */
    private fun openPermissionSettings() {
        val component = ComponentName(
            this,
            BankNotificationListener::class.java,
        )
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS).apply {
                putExtra(
                    Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                    component.flattenToString(),
                )
            }
        } else {
            Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    /**
     * Apps instaladas que se pueden abrir (con actividad de lanzamiento),
     * ordenadas por nombre visible.
     *
     * Se listan gracias al bloque `<queries>` del manifiesto, sin el permiso
     * restringido QUERY_ALL_PACKAGES.
     */
    private fun getLaunchableApps(): List<Map<String, String>> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = packageManager.queryIntentActivities(intent, 0)

        val apps = linkedMapOf<String, String>()
        for (info in resolved) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == packageName) continue
            val label = info.loadLabel(packageManager).toString()
            if (!apps.containsKey(pkg)) {
                apps[pkg] = label
            }
        }

        return apps.entries
            .map { mapOf("packageName" to it.key, "label" to it.value) }
            .sortedBy { it["label"]?.lowercase() ?: "" }
    }

    private fun getAllowedPackages(): List<String> {
        return NotificationPrefs.getAllowedPackages(applicationContext).toList()
    }

    private fun setAllowedPackages(packages: List<String>) {
        NotificationPrefs.setAllowedPackages(applicationContext, packages)
    }

    /** Entradas capturadas, la más reciente primero. */
    private fun getCaptured(): List<Map<String, Any?>> {
        val store = CapturedNotificationStore(applicationContext)
        val entries = store.readAll()
        val result = ArrayList<Map<String, Any?>>(entries.size)
        for (entry in entries) {
            result.add(jsonToMap(entry))
        }
        return result
    }

    private fun jsonToMap(entry: JSONObject): Map<String, Any?> {
        val map = HashMap<String, Any?>()
        val keys = entry.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            map[key] = entry.opt(key)
        }
        if (!map.containsKey("postTime")) {
            map["postTime"] = 0L
        }
        return map
    }

    companion object {
        private const val CHANNEL = "mi_plata/notifications"
    }
}
