package ir.campus.sharif_rush

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var rushAudio: RushAudio? = null

    override fun onPause() {
        rushAudio?.pause()
        super.onPause()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        rushAudio?.close()
        rushAudio = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val store = getSharedPreferences("campus", MODE_PRIVATE)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        rushAudio = RushAudio(this, messenger)
        val queue = messenger.makeBackgroundTaskQueue()
        MethodChannel(messenger, "ir.campus.sharif_rush.profile",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE, queue
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "read" -> result.success(store.getString("profile.v1", null))
                "write" -> result.success(store.edit().putString("profile.v1", call.arguments as String).commit())
                else -> result.notImplemented()
            }
        }
    }
}
