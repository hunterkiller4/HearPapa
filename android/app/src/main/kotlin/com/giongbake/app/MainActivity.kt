package com.giongbake.app

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.giongbake.app/asset_key"
    private val prefsName = "giong_ba_ke_asset_key"
    private val wrappedKeyPreference = "wrapped_asset_key"
    private val androidKeyAlias = "giong_ba_ke_asset_wrapper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isKeystoreAvailable" -> result.success(isKeystoreAvailable())
                "prepareAssetKey" -> {
                    val keyBase64 = call.argument<String>("keyBase64")
                    if (keyBase64.isNullOrEmpty()) {
                        result.error("missing-key", "Asset key is missing", null)
                    } else {
                        try {
                            val keyBytes = Base64.decode(keyBase64, Base64.NO_WRAP)
                            if (keyBytes.size != 32) {
                                result.error("invalid-key", "Asset key must be 32 bytes", null)
                            } else {
                                storeWrappedAssetKey(keyBytes)
                                result.success(null)
                            }
                        } catch (error: Exception) {
                            result.error("keystore-error", error.javaClass.simpleName, null)
                        }
                    }
                }
                "readAssetKey" -> {
                    try {
                        val keyBytes = readWrappedAssetKey()
                        if (keyBytes == null) {
                            result.success(null)
                        } else {
                            result.success(Base64.encodeToString(keyBytes, Base64.NO_WRAP))
                        }
                    } catch (error: Exception) {
                        result.error("keystore-error", error.javaClass.simpleName, null)
                    }
                }
                "clearAssetKey" -> {
                    getSharedPreferences(prefsName, Context.MODE_PRIVATE)
                        .edit()
                        .remove(wrappedKeyPreference)
                        .apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isKeystoreAvailable(): Boolean {
        return try {
            val keyStore = KeyStore.getInstance("AndroidKeyStore")
            keyStore.load(null)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun getOrCreateWrapperKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore")
        keyStore.load(null)
        val existing = keyStore.getKey(androidKeyAlias, null) as? SecretKey
        if (existing != null) return existing

        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            "AndroidKeyStore"
        )
        val spec = KeyGenParameterSpec.Builder(
            androidKeyAlias,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }

    private fun storeWrappedAssetKey(assetKey: ByteArray) {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        val keyStore = KeyStore.getInstance("AndroidKeyStore")
        keyStore.load(null)
        val wrapper = getOrCreateWrapperKey()
        cipher.init(Cipher.ENCRYPT_MODE, wrapper)
        val nonce = cipher.iv
        val ciphertext = cipher.doFinal(assetKey)
        val wrapped = ByteArray(nonce.size + ciphertext.size)
        System.arraycopy(nonce, 0, wrapped, 0, nonce.size)
        System.arraycopy(ciphertext, 0, wrapped, nonce.size, ciphertext.size)
        getSharedPreferences(prefsName, Context.MODE_PRIVATE)
            .edit()
            .putString(wrappedKeyPreference, Base64.encodeToString(wrapped, Base64.NO_WRAP))
            .apply()
    }

    private fun readWrappedAssetKey(): ByteArray? {
        val encoded = getSharedPreferences(prefsName, Context.MODE_PRIVATE)
            .getString(wrappedKeyPreference, null)
            ?: return null
        val wrapped = Base64.decode(encoded, Base64.NO_WRAP)
        if (wrapped.size < 28) return null
        val nonce = wrapped.copyOfRange(0, 12)
        val ciphertext = wrapped.copyOfRange(12, wrapped.size)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        val wrapper = getOrCreateWrapperKey()
        cipher.init(Cipher.DECRYPT_MODE, wrapper, GCMParameterSpec(128, nonce))
        val assetKey = cipher.doFinal(ciphertext)
        if (assetKey.size != 32) return null
        return assetKey
    }
}
