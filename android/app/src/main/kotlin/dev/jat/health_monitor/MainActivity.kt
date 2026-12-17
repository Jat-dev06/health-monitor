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
                    chip = call.argument<String>("chip") ?: "NEXT DOSE",
                    headline = call.argument<String>("headline") ?: "",
                    sub = call.argument<String>("sub") ?: "",
                    time = call.argument<String>("time") ?: "",
                    showChip = call.argument<Boolean>("showChip") ?: true,
                )
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
