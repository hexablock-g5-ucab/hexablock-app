package com.ucab.hexablock

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

internal class LocalHighScoreDatabase(context: Context) :
    SQLiteOpenHelper(context, "hexablock_records.db", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE high_scores (" +
                "game_id TEXT NOT NULL PRIMARY KEY, " +
                "score INTEGER NOT NULL CHECK (score >= 0))",
        )
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        error("No migration defined from version $oldVersion to $newVersion")
    }

    fun read(gameId: String): Long = read(readableDatabase, gameId)

    fun keepBest(gameId: String, candidate: Long): Long {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.execSQL(
                "INSERT OR IGNORE INTO high_scores (game_id, score) VALUES (?, ?)",
                arrayOf<Any>(gameId, candidate),
            )
            db.execSQL(
                "UPDATE high_scores SET score = ? WHERE game_id = ? AND score < ?",
                arrayOf<Any>(candidate, gameId, candidate),
            )
            val best = read(db, gameId)
            db.setTransactionSuccessful()
            return best
        } finally {
            db.endTransaction()
        }
    }

    private fun read(db: SQLiteDatabase, gameId: String): Long =
        db.rawQuery("SELECT score FROM high_scores WHERE game_id = ?", arrayOf(gameId))
            .use { rows -> if (rows.moveToFirst()) rows.getLong(0) else 0L }
}
