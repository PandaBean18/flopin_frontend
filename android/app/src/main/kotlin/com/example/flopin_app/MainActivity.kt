package com.example.flopin_app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.flopin.app/gallery"
    private val PICK_IMAGE_REQUEST = 1024
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "openGallery") {
                pendingResult = result
                val intent = Intent(Intent.ACTION_PICK, MediaStore.Images.Media.EXTERNAL_CONTENT_URI)
                startActivityForResult(intent, PICK_IMAGE_REQUEST)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PICK_IMAGE_REQUEST) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val selectedImageUri: Uri? = data.data
                
                // FIXED: Copy the file into our app's private sandbox drawer instead of reading it in place
                val stagedFilePath = copyFileToCache(selectedImageUri)
                
                if (stagedFilePath != null) {
                    pendingResult?.success(stagedFilePath)
                } else {
                    pendingResult?.error("STAGING_DISASTER", "Failed to cache target file bytes", null)
                }
            } else {
                pendingResult?.success(null)
            }
            pendingResult = null
        }
    }

    // Streams bytes from the system content provider directly into our application's cache directory
    private fun copyFileToCache(contentUri: Uri?): String? {
        if (contentUri == null) return null
        try {
            val inputStream: InputStream? = contentResolver.openInputStream(contentUri)
            val tempFile = File(context.cacheDir, "staged_sticker_${System.currentTimeMillis()}.jpg")
            
            inputStream?.use { input ->
                FileOutputStream(tempFile).use { output ->
                    val buffer = ByteArray(4 * 1024) // 4KB chunks
                    var read: Int
                    while (input.read(buffer).also { read = it } != -1) {
                        output.write(buffer, 0, read)
                    }
                    output.flush()
                }
            }
            return tempFile.absolutePath // Returns a file path Dart can access directly
        } catch (e: Exception) {
            e.printStackTrace()
            return null
        }
    }
}