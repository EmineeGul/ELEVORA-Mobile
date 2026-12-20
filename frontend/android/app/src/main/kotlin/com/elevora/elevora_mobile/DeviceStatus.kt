package com.elevora.elevora_mobile

import android.Manifest.permission
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.system.Os
import android.system.OsConstants
import java.io.File
import java.util.ArrayDeque

internal class DeviceStatus(private val context: Context) {
    @Suppress("DEPRECATION")
    private val declared = runCatching {
        context.packageManager.getPackageInfo(context.packageName, PackageManager.GET_PERMISSIONS)
            .requestedPermissions.orEmpty().toSet()
    }.getOrNull()

    private fun granted(name: String) =
        context.checkSelfPermission(name) == PackageManager.PERMISSION_GRANTED

    private fun status(vararg names: String): String {
        val requested = declared ?: return "unknown"
        if (names.none { it in requested }) return "unneeded"
        return if (names.any { it in requested && granted(it) }) "granted" else "denied"
    }

    private fun location(): String {
        val access = status(permission.ACCESS_FINE_LOCATION, permission.ACCESS_COARSE_LOCATION)
        if (access != "granted" || Build.VERSION.SDK_INT < 29) return access
        return if (granted(permission.ACCESS_BACKGROUND_LOCATION)) "granted" else "foreground"
    }

    private fun photos(): String {
        if (Build.VERSION.SDK_INT < 33) return status(permission.READ_EXTERNAL_STORAGE)
        val images = status(permission.READ_MEDIA_IMAGES)
        if (Build.VERSION.SDK_INT >= 34 && images != "granted" &&
            granted(permission.READ_MEDIA_VISUAL_USER_SELECTED)) return "selected"
        return images
    }

    private fun notifications(): String {
        if (Build.VERSION.SDK_INT < 24) return "unknown"
        val manager = context.getSystemService(NotificationManager::class.java) ?: return "unknown"
        return if (manager.areNotificationsEnabled()) "granted" else "denied"
    }

    private fun internet(): String {
        val manager = context.getSystemService(ConnectivityManager::class.java) ?: return "unknown"
        val network = manager.activeNetwork ?: return "offline"
        val capabilities = manager.getNetworkCapabilities(network) ?: return "unknown"
        return when {
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) -> "validated"
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_CAPTIVE_PORTAL) -> "portal"
            else -> "unverified"
        }
    }

    private fun query(read: () -> String) = runCatching(read).getOrDefault("unknown")

    @Suppress("DEPRECATION")
    private fun version(): String {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        val build = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()
        return info.versionName?.takeIf { it.isNotBlank() }?.let { "$it ($build)" } ?: "unknown"
    }

    // Measure regular files only. Picker caches can contain the only copy of an upload.
    fun cacheBytes(): Long {
        val pending = ArrayDeque<File>()
        pending.add(context.cacheDir)
        context.externalCacheDirs.filterNotNull().distinct().forEach { pending.add(it) }
        var bytes = 0L
        while (pending.isNotEmpty()) {
            val file = pending.removeFirst()
            val stat = Os.lstat(file.absolutePath)
            when {
                OsConstants.S_ISREG(stat.st_mode) -> bytes += stat.st_size
                OsConstants.S_ISDIR(stat.st_mode) ->
                    checkNotNull(file.listFiles()).forEach { pending.add(it) }
            }
        }
        return bytes
    }

    fun read() = mapOf(
        "version" to query { version() },
        "camera" to query { status(permission.CAMERA) },
        "photos" to query { photos() },
        // Documents are selected through the system picker with per-file grants.
        "files" to query {
            if (Build.VERSION.SDK_INT >= 30) "unneeded" else status(permission.READ_EXTERNAL_STORAGE)
        },
        "location" to query { location() },
        "notifications" to query { notifications() },
        "internet" to query { internet() }
    )
}
