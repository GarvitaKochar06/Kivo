package dev.spendex.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar
import java.util.TimeZone

class DailyReminder : BroadcastReceiver() {
    companion object {
        const val channel = "journal_checkins"
        fun configure(ctx: Context, times: List<Int>) {
            require(times.isEmpty() || (times.size == 2 && times.all { it in 0..1439 } && times[0] < times[1]))
            val prefs = ctx.getSharedPreferences("reminders", Context.MODE_PRIVATE)
            check(prefs.edit().putString("times", times.joinToString(",")).commit())
            schedule(ctx)
        }

        fun load(ctx: Context): List<Int> =
            ctx.getSharedPreferences("reminders", Context.MODE_PRIVATE)
                .getString("times", "")!!.split(",").mapNotNull { it.toIntOrNull() }

        fun schedule(ctx: Context) {
            val alarm = checkNotNull(ctx.getSystemService(AlarmManager::class.java))
            val times = load(ctx)
            for (i in 0..1) {
                val intent = Intent(ctx, DailyReminder::class.java).putExtra("slot", i)
                val pending = PendingIntent.getBroadcast(ctx, 410+i, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
                alarm.cancel(pending)
                if (times.size != 2) {
                    ctx.getSystemService(NotificationManager::class.java)?.cancel(410+i)
                    continue
                }
                val calendar = Calendar.getInstance(TimeZone.getTimeZone("Asia/Kolkata")).apply {
                    set(Calendar.HOUR_OF_DAY, times[i] / 60)
                    set(Calendar.MINUTE, times[i] % 60)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                    if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
                }
                alarm.setInexactRepeating(AlarmManager.RTC_WAKEUP, calendar.timeInMillis,
                    AlarmManager.INTERVAL_DAY, pending)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (load(context).size != 2) return
        if (intent.action == Intent.ACTION_BOOT_COMPLETED || intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            schedule(context)
            return
        }
        val i = intent.getIntExtra("slot", -1)
        if (i !in 0..1) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= 24 && !manager.areNotificationsEnabled()) return
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(channel, "Daily check-ins", NotificationManager.IMPORTANCE_DEFAULT))
            Notification.Builder(context,channel)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(context, 712, Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP), PendingIntent.FLAG_IMMUTABLE)
        val notice = builder.setSmallIcon(dev.spendex.app.R.drawable.ic_reminder)
            .setContentTitle(if (i == 0) "Morning briefing" else "Evening recap")
            .setContentText(if (i == 0) "Open your journal to check your daily budget." else "Open your journal to review today's entries.")
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setContentIntent(open).setAutoCancel(true).build()
        try { manager.notify(410+i, notice) } catch (_: SecurityException) { /* Permission revoked */ }
    }
}

