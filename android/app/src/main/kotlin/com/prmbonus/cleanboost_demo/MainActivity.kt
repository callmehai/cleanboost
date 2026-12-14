package com.prmbonus.cleanboost_demo

import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val SMS_CHANNEL = "com.prmbonus.cleanboost_demo/sms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getInboxSms") {
                try {
                    val messages = mutableListOf<Map<String, Any?>>()
                    val projection = arrayOf(
                        Telephony.Sms.Inbox._ID,
                        Telephony.Sms.Inbox.ADDRESS,
                        Telephony.Sms.Inbox.BODY,
                        Telephony.Sms.Inbox.DATE
                    )
                    val cursor = contentResolver.query(
                        Telephony.Sms.Inbox.CONTENT_URI,
                        projection,
                        null,
                        null,
                        "${Telephony.Sms.Inbox.DATE} DESC LIMIT 50"
                    )
                    cursor?.use {
                        val idIdx = it.getColumnIndex(Telephony.Sms.Inbox._ID)
                        val addressIdx = it.getColumnIndex(Telephony.Sms.Inbox.ADDRESS)
                        val bodyIdx = it.getColumnIndex(Telephony.Sms.Inbox.BODY)
                        val dateIdx = it.getColumnIndex(Telephony.Sms.Inbox.DATE)
                        while (it.moveToNext()) {
                            val id = if (idIdx != -1) it.getString(idIdx) else null
                            val address = if (addressIdx != -1) it.getString(addressIdx) else null
                            val body = if (bodyIdx != -1) it.getString(bodyIdx) else null
                            val date = if (dateIdx != -1) it.getLong(dateIdx) else null
                            val uniqueId = id ?: "${address}_${date}_${body?.hashCode()}"
                            messages.add(
                                mapOf(
                                    "id" to uniqueId,
                                    "address" to address,
                                    "body" to body,
                                    "date" to date
                                )
                            )
                        }
                    }
                    result.success(messages)
                } catch (e: Exception) {
                    result.error("SMS_QUERY_ERROR", e.localizedMessage, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
