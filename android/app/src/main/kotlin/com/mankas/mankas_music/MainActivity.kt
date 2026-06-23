package com.mankas.mankas_music

import android.net.Uri
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.mankas.mankas_music/media"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "deleteMedia" -> {
                        val path = call.argument<String>("path")
                        if (path != null) {
                            try {
                                val deleted = deleteByPath(path)
                                result.success(deleted)
                            } catch (e: Exception) {
                                result.error("DELETE_FAILED", e.message, null)
                            }
                        } else {
                            result.error("INVALID_PATH", "Path is null", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun deleteByPath(path: String): Boolean {
        // Try 1: Direct file delete (works on Android < 10 or app-specific dirs)
        val file = java.io.File(path)
        if (file.exists() && file.delete()) {
            // Also remove from MediaStore
            contentResolver.delete(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                MediaStore.Audio.Media.DATA + "=?",
                arrayOf(path)
            )
            return true
        }

        // Try 2: Delete via MediaStore using _DATA column
        val uri = queryMediaStoreUri(path)
        if (uri != null) {
            val deleted = contentResolver.delete(uri, null, null)
            return deleted > 0
        }

        return false
    }

    private fun queryMediaStoreUri(path: String): Uri? {
        val projection = arrayOf(MediaStore.Audio.Media._ID)
        val selection = "${MediaStore.Audio.Media.DATA} = ?"
        val selectionArgs = arrayOf(path)

        contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val id = cursor.getLong(cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID))
                return Uri.withAppendedPath(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id.toString())
            }
        }
        return null
    }
}
