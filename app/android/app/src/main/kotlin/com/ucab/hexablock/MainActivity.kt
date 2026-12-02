package com.ucab.hexablock

import android.database.sqlite.SQLiteException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    private var highScores: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val context = applicationContext
        highScores = MethodChannel(
            messenger,
            "com.ucab.hexablock/high_scores",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method != "read" && call.method != "keepBest") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val gameId = call.argument<String>("gameId")
                val candidate = call.argument<Number>("score")?.toLong()
                if (gameId.isNullOrBlank() ||
                    (call.method == "keepBest" && (candidate == null || candidate < 0))
                ) {
                    result.error("invalid_input", "Invalid game ID or score", null)
                    return@setMethodCallHandler
                }
                try {
                    val score = LocalHighScoreDatabase(context).use { store ->
                        if (call.method == "read") store.read(gameId)
                        else store.keepBest(gameId, checkNotNull(candidate))
                    }
                    result.success(score)
                } catch (_: SQLiteException) {
                    result.error("storage_unavailable", "Could not access local records", null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        highScores?.setMethodCallHandler(null)
        highScores = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
