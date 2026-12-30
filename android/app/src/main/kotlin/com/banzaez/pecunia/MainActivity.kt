package com.banzaez.pecunia

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var quickChannel: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        quickChannel?.invokeMethod("changed", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        quickChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pecunia/quick")
        quickChannel?.setMethodCallHandler { call, result ->
            if (call.method != "consume") {
                result.notImplemented()
            } else {
                val type = intent.action?.removePrefix("com.banzaez.pecunia.quick.")
                if (type == "expense" || type == "income") {
                    intent.action = null
                    result.success(type)
                } else {
                    result.success(null)
                }
            }
        }
        val scanner = ShoppingScanner(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pecunia/shopping")
            .setMethodCallHandler(scanner)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val isDebuggable = (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!isDebuggable) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
