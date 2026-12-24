package com.ashhadu.app

import android.annotation.SuppressLint
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.util.AtomicFile
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONException
import java.io.File
import java.io.FileNotFoundException

/**
 * Shows the alerts that the Dart side planned, without needing Flutter to run.
 *
 * The whole plan (weeks of alerts) is kept in one file. Only the next few are
 * set as phone alarms; each alarm that goes off sets the following ones.
 * Alerts whose time has passed, for example while the phone was off, are shown
 * only until their "until" time.
 */
object AlertScheduler {
    private const val TAG = "AlertScheduler"
    private const val LAST_CHECK = "lastCheck"

    /** As in alert_service.dart. */
    private const val FRIDAY_ID = 4

    /** More than one, so that a single lost alarm does not stop the rest. */
    private const val ALARMS = 8

    private class Alert(
        val at: Long,
        val until: Long,
        val id: Int,
        val channel: String,
        val title: String,
        val body: String,
    )

    fun replace(context: Context, json: String) {
        val file = file(context)
        val stream = file.startWrite()
        try {
            stream.write(json.toByteArray())
            file.finishWrite(stream)
        } catch (e: Exception) {
            file.failWrite(stream)
            throw e
        }
        setAlarms(context, load(context))
    }

    /** Shows what is due and sets the next alarms. */
    fun refresh(context: Context) {
        val alerts = load(context)
        showDue(context, alerts)
        setAlarms(context, alerts)
    }

    private fun showDue(context: Context, alerts: List<Alert>) {
        val prefs = storage(context).getSharedPreferences("alerts", Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        var last = prefs.getLong(LAST_CHECK, 0)
        // The phone's clock was moved back.
        if (last > now) last = now - 60_000
        prefs.edit().putLong(LAST_CHECK, now).commit()
        alerts.filter { it.at in (last + 1)..now && it.until > now }.forEach { show(context, it) }
    }

    @SuppressLint("MissingPermission") // Without permission Android ignores it.
    private fun show(context: Context, alert: Alert) {
        // Its own action, so that Android passes it on to an app already open.
        val open = Intent(context, MainActivity::class.java)
            .setAction(if (alert.id == FRIDAY_ID) MainActivity.OPEN_FRIDAY else MainActivity.OPEN)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val builder = NotificationCompat.Builder(context, alert.channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(0xFF14523D.toInt())
            .setContentTitle(alert.title)
            .setContentText(alert.body)
            .setWhen(alert.at)
            .setShowWhen(true)
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(
                PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE),
            )
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) applyOldStyle(context, builder, alert)
        NotificationManagerCompat.from(context).notify(alert.id, builder.build())
    }

    /** Before Android 8 there are no channels to hold the sound and vibration. */
    private fun applyOldStyle(
        context: Context,
        builder: NotificationCompat.Builder,
        alert: Alert,
    ) {
        if (alert.channel == "silent") return
        builder.priority = NotificationCompat.PRIORITY_HIGH
        // A channel with a sound has the name of its file.
        val sound = soundId(context, alert.channel)
        if (sound != 0) {
            builder.setSound(Uri.parse("android.resource://${context.packageName}/$sound"))
        }
        builder.setDefaults(NotificationCompat.DEFAULT_VIBRATE)
    }

    /** 0 if there is no such sound. */
    @SuppressLint("DiscouragedApi") // The names come from the Dart side.
    fun soundId(context: Context, name: String): Int =
        context.resources.getIdentifier(name, "raw", context.packageName)

    private fun setAlarms(context: Context, alerts: List<Alert>) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        val next = alerts.map { it.at }.filter { it > now }.distinct().sorted().take(ALARMS)
        for (slot in 0 until ALARMS) {
            val alarm = PendingIntent.getBroadcast(
                context,
                slot,
                Intent(context, AlertReceiver::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val at = next.getOrNull(slot)
            if (at == null) manager.cancel(alarm) else setAlarm(manager, at, alarm)
        }
    }

    private fun setAlarm(manager: AlarmManager, at: Long, alarm: PendingIntent) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()) {
            try {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm)
                return
            } catch (e: SecurityException) {
                Log.w(TAG, "Exact alarms were just turned off", e)
            }
        }
        // Without the permission Android may deliver it late.
        manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm)
    }

    private fun load(context: Context): List<Alert> = try {
        val array = JSONArray(file(context).readFully().decodeToString())
        List(array.length()) {
            val o = array.getJSONObject(it)
            Alert(
                o.getLong("at"),
                o.getLong("until"),
                o.getInt("id"),
                o.getString("channel"),
                o.getString("title"),
                o.getString("body"),
            )
        }
    } catch (e: FileNotFoundException) {
        emptyList()
    } catch (e: JSONException) {
        Log.e(TAG, "Unreadable plan", e)
        emptyList()
    }

    private fun file(context: Context) = AtomicFile(File(storage(context).filesDir, "alerts.json"))

    /** Readable after a restart even before the phone is first unlocked. */
    private fun storage(context: Context): Context = context.createDeviceProtectedStorageContext()
}

/** Runs for our own alarms, and when the phone restarts or its clock changes. */
class AlertReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = AlertScheduler.refresh(context)
}
