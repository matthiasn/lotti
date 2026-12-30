package com.matthiasn.lotti

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.IOException
import java.util.UUID
import kotlin.concurrent.thread

/**
 * Lets the user choose ZIPs of any size and copies them, in pieces, into the
 * app's cache, where the import can read them at any position.
 *
 * `pick` answers with a list of `name` and `path`, empty when nothing was
 * chosen. `forget` deletes copies this plugin made. Copies of an earlier
 * import that was never finished are deleted when a new choice begins with
 * none kept, unless files are still being copied for another one.
 */
class ZipPickerPlugin : FlutterPlugin, MethodCallHandler, ActivityAware,
    PluginRegistry.ActivityResultListener {

    companion object {
        /** Must match `ZipPicker` on the Dart side. */
        const val CHANNEL = "com.matthiasn.lotti/zip_picker"
        private const val REQUEST_CODE = 0x21b7
    }

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val mainHandler = Handler(Looper.getMainLooper())
    private var activityBinding: ActivityPluginBinding? = null
    private var pending: Result? = null

    /** Choices whose files are being copied. Used on the main thread only. */
    private var copying = 0

    private val folder get() = File(context.cacheDir, "social_import")

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(
        binding: ActivityPluginBinding,
    ) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() =
        onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "pick" -> pick(call.arguments<List<String>>().orEmpty(), result)
            "forget" -> {
                call.arguments<List<String>>().orEmpty().forEach(::delete)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Copies outside [kept] belong to a choice that is being replaced. */
    private fun pick(kept: List<String>, result: Result) {
        val activity = activityBinding?.activity
        if (activity == null || pending != null) {
            result.success(emptyList<Any>())
            return
        }
        // Dart cannot name files to keep whose paths it does not have yet.
        if (copying == 0) {
            folder.listFiles()?.forEach {
                if (it.path !in kept) it.delete()
            }
        }
        pending = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/zip")
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        activity.startActivityForResult(intent, REQUEST_CODE)
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        val clip = data?.clipData
        val uris = when {
            resultCode != Activity.RESULT_OK -> emptyList()
            clip != null -> List(clip.itemCount) { clip.getItemAt(it).uri }
            else -> listOfNotNull(data?.data)
        }
        copying++
        thread {
            val copies = mutableListOf<File>()
            try {
                val files = uris.map { copy(it, copies) }
                mainHandler.post {
                    copying--
                    result.success(files)
                }
            } catch (exception: Exception) {
                // No space left, or the provider took the file away. Dart
                // gets no path, so nobody else would delete these.
                copies.forEach { it.delete() }
                mainHandler.post {
                    copying--
                    result.error("copy_failed", exception.message, null)
                }
            }
        }
        return true
    }

    /** Adds the file it writes to [copies], also when that breaks off. */
    private fun copy(uri: Uri, copies: MutableList<File>): Map<String, String> {
        folder.mkdirs()
        val target = File(folder, "${UUID.randomUUID()}.zip")
        copies.add(target)
        val input = context.contentResolver.openInputStream(uri)
            ?: throw IOException("Cannot open the chosen file")
        input.use { source ->
            target.outputStream().use { source.copyTo(it) }
        }
        return mapOf("name" to nameOf(uri), "path" to target.path)
    }

    private fun nameOf(uri: Uri): String = context.contentResolver
        .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
        ?.use { if (it.moveToFirst()) it.getString(0) else null }
        ?: "export.zip"

    private fun delete(path: String) {
        val file = File(path)
        if (file.parentFile == folder) file.delete()
    }
}
