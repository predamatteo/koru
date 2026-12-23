package com.dev.koru.db

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import androidx.test.core.app.ApplicationProvider
import com.google.common.truth.Truth.assertThat
import java.io.File
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * ARCH-04 — Contract test INTERNO al nativo.
 *
 * Costruisce un DB SQLite con ESATTAMENTE le tabelle/colonne dichiarate in
 * [DbSchema] (un proxy minimale dello schema Drift, costruito SOLO da [DbSchema]
 * così non duplica nomi a mano) ed esegue OGNI read query di [NativeDatabase]
 * contro di esso. Se una query referenzia una colonna/tabella non presente in
 * [DbSchema] (un typo, o una query nuova che dimentica di aggiungere la sua
 * colonna a [DbSchema]) il driver SQLite lancia "no such column/table" e il
 * test fallisce.
 *
 * → Cattura il "drift INTERNO" (NativeDatabase che diverge da DbSchema) a
 *   test-time invece che silenziosamente a runtime (rawQuery fallita ⇒
 *   risultato vuoto ⇒ enforcement spento). Il "drift CROSS-RUNTIME" (Drift che
 *   diverge da DbSchema) è coperto dal test Dart gemello.
 *
 * Robolectric fornisce un'implementazione SQLite reale in-JVM, quindi
 * [NativeDatabase] gira esattamente come on-device, incluso il path
 * [NativeDatabase.findDbFile] (il file finisce in `context.filesDir`).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class DbSchemaContractTest {

    private val ctx: Context get() = ApplicationProvider.getApplicationContext()
    private val profileId = 1

    @Before
    fun setUp() {
        // Chiudi eventuale handle residuo da un test precedente, poi crea da
        // zero il file `koru.db` dove findDbFile lo cerca (filesDir).
        NativeDatabase.close()
        val dbFile = File(ctx.filesDir, DbSchema.DB_NAME)
        if (dbFile.exists()) dbFile.delete()
        createSchemaFromDbSchema(dbFile)
    }

    @After
    fun tearDown() {
        NativeDatabase.close()
        File(ctx.filesDir, DbSchema.DB_NAME).delete()
    }

    // ─── read queries: nessuna deve lanciare "no such column/table" ──────────

    @Test
    fun getEnabledProfiles_matchesSchema() {
        // Non asseriamo sul contenuto (il DB è vuoto): l'asserzione è "non
        // lancia". Una colonna mancante in DbSchema farebbe esplodere qui.
        assertThat(NativeDatabase.getEnabledProfiles(ctx)).isEmpty()
    }

    @Test
    fun getAppRelationsForProfile_matchesSchema() {
        assertThat(NativeDatabase.getAppRelationsForProfile(ctx, profileId)).isEmpty()
    }

    @Test
    fun getIntervalsForProfile_matchesSchema() {
        assertThat(NativeDatabase.getIntervalsForProfile(ctx, profileId)).isEmpty()
    }

    @Test
    fun getWifiSsidsByProfile_matchesSchema() {
        assertThat(NativeDatabase.getWifiSsidsByProfile(ctx)).isEmpty()
    }

    @Test
    fun getAllWebsiteRulesForEnabledProfiles_matchesSchema() {
        // Esercita anche il JOIN website_rules × profiles (alias w/p): se una
        // delle due tabelle perde una colonna usata nel join/WHERE, fallisce.
        assertThat(NativeDatabase.getAllWebsiteRulesForEnabledProfiles(ctx)).isEmpty()
    }

    // ─── write queries (log/usage): stessi nomi colonna, stesso contratto ────

    @Test
    fun writeQueries_matchSchema() {
        val now = System.currentTimeMillis()
        NativeDatabase.insertRestrictedAccessEvent(
            ctx, "com.foo", eventType = 0, restrictionType = 0, timestamp = now,
        )

        // Verifica che gli INSERT siano davvero atterrati nelle colonne giuste
        // (non solo "non ha lanciato"): un INSERT con colonna sbagliata
        // fallirebbe sopra, ma confermiamo anche il round-trip.
        countRows(DbSchema.RestrictedAccessEvents.TABLE).let { assertThat(it).isEqualTo(1) }
    }

    // ─── helpers ─────────────────────────────────────────────────────────────

    private fun countRows(table: String): Int {
        val db = NativeDatabase.open(ctx)
        db.rawQuery("SELECT COUNT(*) FROM $table", null).use { c ->
            return if (c.moveToFirst()) c.getInt(0) else -1
        }
    }

    /**
     * Crea le tabelle ESCLUSIVAMENTE dalle costanti di [DbSchema]. Costruendo lo
     * schema da DbSchema (non da literal scritti a mano) garantiamo che il test
     * verifichi NativeDatabase vs DbSchema, non DbSchema vs sé stesso: se
     * NativeDatabase usasse un nome non in DbSchema, la colonna mancherebbe qui
     * e la query esploderebbe. Tipi generici (INTEGER/TEXT) — il contratto è sui
     * NOMI, non sull'affinità.
     */
    private fun createSchemaFromDbSchema(dbFile: File) {
        val db = SQLiteDatabase.openOrCreateDatabase(dbFile, null)
        try {
            db.execSQL(createTable(DbSchema.Profiles.TABLE, profileColumns()))
            db.execSQL(createTable(DbSchema.AppProfileRelations.TABLE, appRelationColumns()))
            db.execSQL(createTable(DbSchema.Intervals.TABLE, intervalColumns()))
            db.execSQL(createTable(DbSchema.WebsiteRules.TABLE, websiteRuleColumns()))
            db.execSQL(createTable(DbSchema.WifiNetworks.TABLE, wifiColumns()))
            db.execSQL(createTable(DbSchema.RestrictedAccessEvents.TABLE, raeColumns()))
        } finally {
            db.close()
        }
    }

    private fun createTable(table: String, columns: List<String>): String =
        "CREATE TABLE $table (" + columns.joinToString(", ") { "$it INTEGER" } + ")"

    private fun profileColumns() = with(DbSchema.Profiles) {
        listOf(
            ID, TITLE, TYPE_COMBINATIONS, ON_CONDITIONS, OPERATOR, DAY_FLAGS,
            BLOCK_NOTIFICATIONS, BLOCK_LAUNCH, IS_ENABLED, IS_LOCKED, ON_UNTIL,
            LOCKED_UNTIL, PAUSED_UNTIL, BLOCKING_MODE, BLOCK_UNSUPPORTED_BROWSERS,
            BLOCK_ADULT_CONTENT, COLOR_HEX, EMOJI, SKIP_ALLOWANCE,
        )
    }

    private fun appRelationColumns() = with(DbSchema.AppProfileRelations) {
        listOf(PACKAGE_NAME, PROFILE_ID, IS_ENABLED, OVERLAY_CONFIG_JSON, BLOCKED_SECTIONS_JSON)
    }

    private fun intervalColumns() = with(DbSchema.Intervals) {
        listOf(ID, PROFILE_ID, FROM_MINUTES, TO_MINUTES, IS_ENABLED)
    }

    private fun websiteRuleColumns() = with(DbSchema.WebsiteRules) {
        listOf(ID, PROFILE_ID, NAME, BLOCKING_TYPE, IS_ANYWHERE_IN_URL, IS_ENABLED)
    }

    private fun wifiColumns() = with(DbSchema.WifiNetworks) { listOf(PROFILE_ID, SSID) }

    private fun raeColumns() = with(DbSchema.RestrictedAccessEvents) {
        listOf(OCCURRED_AT, DAY_START_DATE, PACKAGE_NAME, EVENT_TYPE, RESTRICTION_TYPE)
    }

}
