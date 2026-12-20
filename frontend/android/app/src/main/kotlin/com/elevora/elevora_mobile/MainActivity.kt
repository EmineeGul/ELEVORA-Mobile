package com.elevora.elevora_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import android.content.Intent
import android.net.Uri
import android.provider.Settings

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        SecureStore(applicationContext).register(flutterEngine.dartExecutor.binaryMessenger)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "elevora/storage", StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            if (call.method == "cacheBytes") {
                runCatching { DeviceStatus(applicationContext).cacheBytes() }
                    .onSuccess { result.success(it) }
                    .onFailure { result.error("CACHE_READ_ERROR", null, null) }
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "elevora/customer-contact")
            .setMethodCallHandler { call, result ->
                val value = (call.arguments as? String)?.trim().orEmpty()
                if (value.isEmpty()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                val intent = when (call.method) {
                    "dial" -> Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", value, null))
                    "map" -> Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=" + Uri.encode(value)))
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                result.success(runCatching { startActivity(intent) }.isSuccess)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "elevora/attachment-settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "status") {
                    result.success(DeviceStatus(applicationContext).read())
                } else if (call.method != "open") {
                    result.notImplemented()
                } else {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null))
                    result.success(runCatching { startActivity(intent) }.isSuccess)
                }
            }
    }
}
