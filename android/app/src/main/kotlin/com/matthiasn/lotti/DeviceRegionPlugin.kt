package com.matthiasn.lotti

import android.content.Context
import android.text.format.DateFormat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Exposes Android's own date and time patterns to Flutter, for `DeviceRegion`
 * in `lib/utils/device_region.dart`: the system locale's, region included, with
 * the 24-hour setting applied.
 */
class DeviceRegionPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "com.matthiasn.lotti/device_region")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getDateFormats" -> result.success(dateFormats())
            else -> result.notImplemented()
        }
    }

    private fun dateFormats(): Map<String, String> {
        val locale = context.resources.configuration.locales[0]
        val hour = if (DateFormat.is24HourFormat(context)) "H" else "h"
        fun pattern(skeleton: String) = DateFormat.getBestDateTimePattern(locale, skeleton)
        return mapOf(
            "locale" to locale.toLanguageTag(),
            "date" to pattern("yMd"),
            "time" to pattern("${hour}m"),
            "dateTime" to pattern("yMd${hour}m"),
            "longDateTime" to pattern("yMMMMEEEEd${hour}msz"),
        )
    }
}
