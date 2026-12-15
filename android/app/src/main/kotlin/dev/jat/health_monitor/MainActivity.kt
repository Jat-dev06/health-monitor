package dev.jat.health_monitor

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.jat.health_monitor/widget"
        ).setMethodCallHandler { call, result ->
            if (call.method == "updateNextDose") {
                NextDoseWidgetProvider.updateAll(
                    this,
                    call.argument<String>("title") ?: "My Health",
                    call.argument<String>("body") ?: "",
                )
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
