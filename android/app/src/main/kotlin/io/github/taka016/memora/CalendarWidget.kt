package io.github.taka016.memora

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import es.antonborri.home_widget.HomeWidgetPlugin
import java.io.File
import java.time.LocalDate
import java.util.concurrent.Executors

internal const val CALENDAR_SELECT_ACTION = "io.github.taka016.memora.action.CALENDAR_SELECT"
internal const val CALENDAR_REFRESH_ACTION = "io.github.taka016.memora.action.CALENDAR_REFRESH"
private const val CALENDAR_DATE_EXTRA = "date"
private const val CALENDAR_RENDERED_DAY_EXTRA = "renderedDay"
private const val CALENDAR_TODAY_EXTRA = "today"
private const val CALENDAR_UPDATE_INTERVAL_MILLIS = 60_000L
private const val LAST_CALENDAR_UPDATE_NOTIFICATION_KEY = "memora_widget_calendar_update_notification_at"

open class CalendarWidgetReceiver : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, widgetIds: IntArray) {
        widgetIds.forEach { updateWidget(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int,
        newOptions: Bundle,
    ) {
        updateWidget(context, manager, widgetId, forceFull = true)
    }

    protected open fun updateWidget(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int,
        forceFull: Boolean = false,
    ) {
        CalendarWidgetRenderer.update(context, manager, widgetId, forceFull)
    }

    override fun onDeleted(context: Context, widgetIds: IntArray) {
        widgetIds.forEach {
            CalendarWidgetData.forgetWidget(context, it)
            CalendarWidgetRenderer.forget(it)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        updates.execute {
            try {
                receive(context, intent)
            } finally {
                pending.finish()
            }
        }
    }

    internal fun receive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (!shouldReceiveCalendarWidgetIntent(context, intent)) return
        when (intent.action) {
            CALENDAR_SELECT_ACTION -> selectDate(context, intent)
            CALENDAR_REFRESH_ACTION -> {
                val widgetId = widgetId(intent)
                if (!isCalendarWidget(context, widgetId)) return
                val date = CalendarWidgetData.selectedDate(context, widgetId)
                CalendarWidgetData.selectDate(context, widgetId, date)
                CalendarWidgetData.startLoading(context, date)
                updateWidget(context, AppWidgetManager.getInstance(context), widgetId)
                requestCalendarRefresh(context, date, force = true)
            }
            AppWidgetManager.ACTION_APPWIDGET_UPDATE -> {
                if (intent.isAutomaticCalendarWidgetUpdate()) {
                    AndroidWidgetUpdateFallbackReceiver.scheduleDateChange(context, AppWidgetManager.getInstance(context))
                    AndroidWidgetUpdateFallbackScheduler.schedule(context)
                    AndroidWidgetUpdateFallbackScheduler.recoverIfOverdue(context)
                    requestCalendarRefresh(context)
                }
            }
        }
    }

    private fun selectDate(context: Context, intent: Intent) {
        val widgetId = widgetId(intent)
        if (!isCalendarWidget(context, widgetId)) return
        val today = LocalDate.now()
        val date = if (intent.getBooleanExtra(CALENDAR_TODAY_EXTRA, false) ||
            intent.getStringExtra(CALENDAR_RENDERED_DAY_EXTRA) != today.toString()
        ) {
            today
        } else {
            runCatching {
                LocalDate.parse(intent.getStringExtra(CALENDAR_DATE_EXTRA))
            }.getOrNull() ?: return
        }
        val previous = CalendarWidgetData.selectedDate(context, widgetId)
        val months = CalendarWidgetData.read(context)?.months.orEmpty()
        CalendarWidgetData.selectDate(context, widgetId, date, today)
        val needsRefresh = needsCalendarWidgetRefresh(previous, date, months)
        if (needsRefresh) CalendarWidgetData.startLoading(context, date)
        updateWidget(context, AppWidgetManager.getInstance(context), widgetId)
        if (needsRefresh) requestCalendarRefresh(context, date)
    }

    private fun isCalendarWidget(context: Context, widgetId: Int): Boolean =
        AppWidgetManager.getInstance(context).getAppWidgetInfo(widgetId)?.provider?.className
            .let { provider ->
                provider == CalendarWidgetReceiver::class.java.name ||
                    provider == CalendarDarkWidgetReceiver::class.java.name ||
                    provider == DailyCalendarWidgetReceiver::class.java.name ||
                    provider == DailyCalendarDarkWidgetReceiver::class.java.name
            }

    companion object {
        private val updates = Executors.newSingleThreadExecutor()
    }

    private fun widgetId(intent: Intent): Int = intent.getIntExtra(
        AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID,
    )
}

internal fun needsCalendarWidgetRefresh(
    previous: LocalDate,
    selected: LocalDate,
    months: Map<LocalDate, CalendarWidgetMonth>,
): Boolean {
    val month = selected.withDayOfMonth(1)
    val stored = months[month] ?: return true
    if (stored.sourceFiles.any { (path, modifiedAt) -> File(path).lastModified() != modifiedAt }) {
        return true
    }
    if (previous.withDayOfMonth(1) == month) return false
    return !months.containsKey(month.minusMonths(1)) || !months.containsKey(month.plusMonths(1))
}

private fun Intent.isAutomaticCalendarWidgetUpdate(): Boolean =
    action == AppWidgetManager.ACTION_APPWIDGET_UPDATE &&
        !getBooleanExtra(HomeWidgetPlugin.TRIGGERED_FROM_HOME_WIDGET, false)

internal fun shouldReceiveCalendarWidgetIntent(
    context: Context,
    intent: Intent,
    nowMillis: Long = System.currentTimeMillis(),
): Boolean {
    if (!intent.isAutomaticCalendarWidgetUpdate()) return true
    val preferences = HomeWidgetPlugin.getData(context)
    val last = preferences.getLong(LAST_CALENDAR_UPDATE_NOTIFICATION_KEY, -1L)
    if (last >= 0 && nowMillis - last in 0 until CALENDAR_UPDATE_INTERVAL_MILLIS) return false
    preferences.edit().putLong(LAST_CALENDAR_UPDATE_NOTIFICATION_KEY, nowMillis).apply()
    return true
}

internal fun calendarWidgetAction(
    context: Context,
    widgetId: Int,
    date: LocalDate? = null,
    today: Boolean = false,
): PendingIntent {
    val action = if (date != null || today) CALENDAR_SELECT_ACTION else CALENDAR_REFRESH_ACTION
    val renderedDay = LocalDate.now().toString()
    val intent = Intent(context, CalendarWidgetReceiver::class.java).apply {
        component = AppWidgetManager.getInstance(context).getAppWidgetInfo(widgetId)?.provider
        this.action = action
        data = Uri.Builder().scheme("memoraCalendar").authority("action")
            .appendPath(widgetId.toString())
            .appendPath(if (today) "today" else date?.toString() ?: "refresh")
            .appendPath(renderedDay).build()
        putExtra(CALENDAR_RENDERED_DAY_EXTRA, renderedDay)
        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
        if (date != null) putExtra(CALENDAR_DATE_EXTRA, date.toString())
        if (today) putExtra(CALENDAR_TODAY_EXTRA, true)
        addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
    }
    return PendingIntent.getBroadcast(
        context, widgetId, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

internal fun requestCalendarRefresh(
    context: Context,
    date: LocalDate? = null,
    force: Boolean = false,
) {
    val uri = Uri.Builder().scheme("memoraWidget").authority("calendarRefresh")
        .apply {
            if (date != null) appendQueryParameter("date", date.toString())
            if (force) appendQueryParameter("force", "true")
        }.build()
    AndroidWidgetBackgroundReceiver.request(context, uri)
}
