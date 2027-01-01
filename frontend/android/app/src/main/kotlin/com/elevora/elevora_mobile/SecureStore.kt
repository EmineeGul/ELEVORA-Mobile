package com.elevora.elevora_mobile

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File
import java.io.FileNotFoundException
import java.security.KeyStore
import java.security.MessageDigest
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal class SecureStore(private val context: Context) {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(
            messenger, CHANNEL, StandardMethodCodec.INSTANCE, messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) = synchronized(storageLock) {
        try {
            val field = call.argument<String>("field")
            val name = when (field) {
                "formDraft", "notificationFeedback" -> {
                    val scope = requireNotNull(call.argument<String>("scope"))
                    require(scope.isNotBlank())
                    val digest = MessageDigest.getInstance("SHA-256").digest(scope.toByteArray())
                    val prefix = if (field == "formDraft") "draft-" else "feedback-"
                    prefix + digest.joinToString("") { "%02x".format(it) }
                }
                "session", "rememberedEmail", "installationId", "photoQuality", "logoutNotice",
                "pendingLogouts" -> requireNotNull(field)
                else -> throw IllegalArgumentException()
            }
            val file = AtomicFile(File(context.noBackupFilesDir, "auth-$name.bin"))
            when (call.method) {
                "read" -> result.success(read(file, name))
                "write" -> {
                    write(file, name, requireNotNull(call.argument<String>("value")))
                    result.success(null)
                }
                "delete" -> {
                    file.delete()
                    check(!file.baseFile.exists() && !File(file.baseFile.path + ".bak").exists() &&
                        !File(file.baseFile.path + ".new").exists())
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (_: Exception) {
            result.error("SECURE_STORAGE_ERROR", null, null)
        }
    }

    private fun read(file: AtomicFile, field: String): String? {
        val encrypted = try {
            file.readFully()
        } catch (error: FileNotFoundException) {
            if (file.baseFile.exists() || File(file.baseFile.path + ".bak").exists()) throw error
            return null
        }
        require(encrypted.size >= IV_BYTES + TAG_BITS / 8)
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.DECRYPT_MODE, key(create = false), GCMParameterSpec(TAG_BITS, encrypted, 0, IV_BYTES))
        cipher.updateAAD(field.toByteArray(Charsets.UTF_8))
        return cipher.doFinal(encrypted, IV_BYTES, encrypted.size - IV_BYTES).toString(Charsets.UTF_8)
    }

    private fun write(file: AtomicFile, field: String, value: String) {
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.ENCRYPT_MODE, key(create = true))
        cipher.updateAAD(field.toByteArray(Charsets.UTF_8))
        val payload = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        val iv = cipher.iv
        check(iv.size == IV_BYTES)
        val encrypted = iv + payload
        val output = file.startWrite()
        try {
            output.write(encrypted)
            output.fd.sync()
            file.finishWrite(output)
        } catch (error: Exception) {
            file.failWrite(output)
            throw error
        }
        // AtomicFile may only log a failed rename. Never acknowledge a stale pair.
        check(file.readFully().contentEquals(encrypted))
    }

    private fun key(create: Boolean): SecretKey {
        val store = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        val existing = store.getKey(KEY_ALIAS, null)
        if (existing is SecretKey) return existing
        check(create && !store.containsAlias(KEY_ALIAS))
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(
                KEY_ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                .setKeySize(256)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .build()
        )
        return generator.generateKey()
    }

    private companion object {
        val storageLock = Any()
        const val CHANNEL = "com.elevora.elevora_mobile/secure_store"
        const val KEYSTORE = "AndroidKeyStore"
        const val KEY_ALIAS = "elevora_mobile_auth_v1"
        const val CIPHER = "AES/GCM/NoPadding"
        const val IV_BYTES = 12
        const val TAG_BITS = 128
    }
}
