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
                        Telephony.Sms._ID,
                        Telephony.Sms.ADDRESS,
                        Telephony.Sms.BODY,
                        Telephony.Sms.DATE,
                        Telephony.Sms.TYPE
                    )
                    // Đọc từ CONTENT_URI (bao gồm cả Hộp thư đến INBOX và Tin nhắn đã gửi SENT)
                    val cursor = contentResolver.query(
                        Telephony.Sms.CONTENT_URI,
                        projection,
                        null,
                        null,
                        "${Telephony.Sms.DATE} DESC LIMIT 100"
                    )
                    cursor?.use {
                        val idIdx = it.getColumnIndex(Telephony.Sms._ID)
                        val addressIdx = it.getColumnIndex(Telephony.Sms.ADDRESS)
                        val bodyIdx = it.getColumnIndex(Telephony.Sms.BODY)
                        val dateIdx = it.getColumnIndex(Telephony.Sms.DATE)
                        val typeIdx = it.getColumnIndex(Telephony.Sms.TYPE)
                        while (it.moveToNext()) {
                            val id = if (idIdx != -1) it.getString(idIdx) else null
                            var address = if (addressIdx != -1) it.getString(addressIdx) else null
                            val body = if (bodyIdx != -1) it.getString(bodyIdx) else null
                            val date = if (dateIdx != -1) it.getLong(dateIdx) else null
                            val type = if (typeIdx != -1) it.getInt(typeIdx) else 1

                            // Nếu là tin nhắn gửi đi (type == MESSAGE_TYPE_SENT == 2), gắn tiền tố gửi đến người nhận
                            if (type == Telephony.Sms.MESSAGE_TYPE_SENT) {
                                address = "Gửi tới: ${address ?: "Người nhận"}"
                            }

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
