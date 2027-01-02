package io.github.taka016.memora

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.time.LocalDate
import java.time.ZoneId

class AndroidWidgetUpdateFallbackReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_CHECK -> recoverPeriodicUpdate(context)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> {
                refreshForDateChange(context)
                recoverPeriodicUpdate(context)
            }
            ACTION_DATE_CHANGE, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED ->
                refreshForDateChange(context)
        }
    }

    private fun recoverPeriodicUpdate(context: Context) {
        AndroidWidgetUpdateFallbackScheduler.schedule(context)
        AndroidWidgetUpdateFallbackScheduler.recoverIfOverdue(context)
    }

    private fun refreshForDateChange(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val widgets = installedWidgets(context, manager)
        scheduleDateChange(context, manager)
        if (widgets.isEmpty()) return

        val today = LocalDate.now()
        if (CalendarWidgetData.scope(context).isNotEmpty() &&
            widgets.values.any { ids -> ids.any { CalendarWidgetData.selectedDate(context, it) == today } } &&
            CalendarWidgetData.read(context)?.months?.containsKey(today.withDayOfMonth(1)) != true
        ) {
            CalendarWidgetData.startLoading(context, today)
            requestCalendarRefresh(context, today)
        }
        for ((provider, ids) in widgets) {
            context.sendBroadcast(Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                component = provider
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                putExtra(HomeWidgetPlugin.TRIGGERED_FROM_HOME_WIDGET, true)
            })
        }
    }

    companion object {
        const val ACTION_CHECK =
            "io.github.taka016.memora.action.CHECK_ANDROID_WIDGET_UPDATE"

        private const val ACTION_DATE_CHANGE =
            "io.github.taka016.memora.action.CALENDAR_DATE_CHANGE"
        private const val DATE_CHANGE_REQUEST_CODE = 2107
        private val widgetProviders = listOf(
            CalendarWidgetReceiver::class.java,
            CalendarDarkWidgetReceiver::class.java,
            DailyCalendarWidgetReceiver::class.java,
            DailyCalendarDarkWidgetReceiver::class.java,
        )

        private fun installedWidgets(context: Context, manager: AppWidgetManager) =
            widgetProviders.map { ComponentName(context, it) }
                .associateWith { manager.getAppWidgetIds(it) }
                .filterValues { it.isNotEmpty() }

        internal fun scheduleDateChange(context: Context, manager: AppWidgetManager) {
            if (installedWidgets(context, manager).isEmpty()) return
            val zone = ZoneId.systemDefault()
            val nextDay = LocalDate.now(zone).plusDays(1).atStartOfDay(zone)
            val intent = Intent(context, AndroidWidgetUpdateFallbackReceiver::class.java)
                .setAction(ACTION_DATE_CHANGE)
            val operation = PendingIntent.getBroadcast(
                context, DATE_CHANGE_REQUEST_CODE, intent, PendingIntent.FLAG_IMMUTABLE,
            )
            context.getSystemService(AlarmManager::class.java).setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, nextDay.toInstant().toEpochMilli(), operation,
            )
        }
    }
}
