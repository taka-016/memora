package io.github.taka016.memora

import android.content.Context
import android.graphics.Color
import es.antonborri.home_widget.HomeWidgetPlugin
import java.io.File
import java.time.LocalDate
import org.json.JSONObject

internal data class CalendarWidgetEvent(
    val id: String,
    val occurrence: String?,
    val title: String,
    val isAllDay: Boolean,
    val color: Int,
    val textColor: Int,
    val timeLabel: String,
    val startMillis: Long = 0L,
    val isExternal: Boolean = false,
    val isHoliday: Boolean = false,
    val isMultiDay: Boolean = false,
    val groupId: String? = null,
    val source: String = "calendar",
    val tripId: String? = null,
    val itineraryItemId: String? = null,
) {
    val openGroupId: String? get() = if (isExternal || isHoliday) null else groupId
    val openEventId: String? get() = if (isHoliday || source == "itinerary" || source == "trip") null else id
}

internal val calendarWidgetEventOrder = compareByDescending<CalendarWidgetEvent> { it.isAllDay }
    .thenBy { it.startMillis }

internal data class CalendarWidgetDay(
    val date: LocalDate,
    val events: List<CalendarWidgetEvent>,
    val holidayName: String? = null,
    val rokuyo: String? = null,
)

internal data class CalendarWidgetMonth(
    val month: LocalDate,
    val days: List<CalendarWidgetDay>,
    val sourceFiles: Map<String, Long> = emptyMap(),
    val lastUpdatedAt: String? = null,
)

internal data class CalendarWidgetCache(
    val cacheScope: String,
    val months: Map<LocalDate, CalendarWidgetMonth>,
    val lastUpdatedAt: String,
    val deviceCalendarOwnerId: String? = null,
    val itineraryLoadError: String = "",
)

internal object CalendarWidgetData {
    private const val CACHE_KEY = "memora_widget_calendar_cache"
    private const val SELECTION_DAY_KEY = "memora_widget_calendar_selection_day"
    private const val SELECTED_DATE_KEY = "memora_widget_calendar_selected_date"
    private const val TARGET_GROUP_KEY = "memora_widget_calendar_selection_scope"
    private var path: String? = null
    private var modifiedAt = -1L
    private var length = -1L
    private var cache: CalendarWidgetCache? = null

    fun scope(context: Context): String =
        HomeWidgetPlugin.getData(context).getString(TARGET_GROUP_KEY, null).orEmpty()

    @Synchronized
    fun read(context: Context): CalendarWidgetCache? = runCatching {
        val prefs = HomeWidgetPlugin.getData(context)
        val cachePath = prefs.getString(CACHE_KEY, null) ?: return@runCatching null
        val file = File(cachePath)
        if (!file.exists()) return@runCatching null
        val currentModifiedAt = file.lastModified()
        val currentLength = file.length()
        if (path != cachePath || modifiedAt != currentModifiedAt || length != currentLength) {
            val root = JSONObject(file.readText(Charsets.UTF_8))
            val months = root.getJSONObject("months")
            val parsedMonths = mutableMapOf<LocalDate, CalendarWidgetMonth>()
            months.keys().forEach { key ->
                val month = months.getJSONObject(key)
                val days = month.getJSONArray("days")
                val parsedDays = (0 until days.length()).map { index ->
                    val day = days.getJSONObject(index)
                    val events = day.getJSONArray("events")
                    CalendarWidgetDay(
                        LocalDate.parse(day.getString("date")),
                        (0 until events.length()).map { eventIndex ->
                            val event = events.getJSONObject(eventIndex)
                            CalendarWidgetEvent(
                                id = event.getString("id"),
                                groupId = event.getString("groupId"),
                                source = event.optString("source", "calendar"),
                                tripId = event.optString("tripId").takeIf { it.isNotBlank() },
                                itineraryItemId = event.optString("itineraryItemId").takeIf { it.isNotBlank() },
                                occurrence = event.optString("occurrence").takeIf { it.isNotBlank() },
                                title = event.getString("title"),
                                isAllDay = event.optBoolean("isAllDay"),
                                isMultiDay = event.optBoolean("isMultiDay"),
                                color = parseColor(event.optString("color")),
                                textColor = parseColor(event.optString("textColor")),
                                timeLabel = event.getString("timeLabel"),
                                startMillis = event.optLong("startMillis"),
                            )
                        },
                        holidayName = day.optString("holidayName").takeIf { !day.isNull("holidayName") && it.isNotBlank() },
                        rokuyo = day.optString("rokuyo").takeIf { !day.isNull("rokuyo") && it.isNotBlank() },
                    )
                }
                val date = LocalDate.parse(key)
                val files = month.optJSONObject("sourceFiles")
                val sourceFiles = files?.keys()?.asSequence()?.associateWith { files.getLong(it) }
                    .orEmpty()
                parsedMonths[date] = CalendarWidgetMonth(
                    date, parsedDays, sourceFiles,
                    month.optString("lastUpdatedAt").takeIf { it.isNotBlank() },
                )
            }
            val loaded = CalendarWidgetCache(
                root.getString("cacheScope"), parsedMonths,
                root.optString("lastUpdatedAt"),
                itineraryLoadError = root.optString("itineraryLoadError"),
                deviceCalendarOwnerId = if (root.isNull("deviceCalendarOwnerId")) null else root.getString("deviceCalendarOwnerId"),
            )
            path = cachePath
            modifiedAt = currentModifiedAt
            length = currentLength
            cache = loaded
        }
        cache?.takeIf {
            it.cacheScope == scope(context)
        }
    }.getOrNull()

    fun readMonth(context: Context, cache: CalendarWidgetCache, month: LocalDate): CalendarWidgetMonth? {
        val stored = cache.months[month] ?: return null
        val aligned = calendarWidgetMonthForDisplay(stored,
            CalendarWidgetDisplaySettings.read(context).weekStartsOnMonday)
        val shared = aligned.copy(days = aligned.days.map { day ->
            day.copy(events = day.events.sortedWith(calendarWidgetEventOrder))
        })
        return DeviceCalendarWidgetSource.read(context, cache, shared)
    }

    fun loadState(context: Context, date: LocalDate): WidgetLoadState =
        WidgetLoadState.fromValue(HomeWidgetPlugin.getData(context).getString(
            calendarWidgetLoadStateKey(scope(context), date), null,
        ))

    fun startLoading(context: Context, date: LocalDate) {
        val groupId = scope(context)
        if (groupId.isEmpty()) return
        HomeWidgetPlugin.getData(context).edit()
            .putString(calendarWidgetLoadStateKey(groupId, date), "loading").apply()
    }

    fun selectedDate(context: Context, widgetId: Int): LocalDate {
        val prefs = HomeWidgetPlugin.getData(context)
        val today = LocalDate.now()
        val todayValue = today.toString()
        val widgetDate = prefs.getString(dateKey(widgetId), null)
        val date = if (widgetDate != null && prefs.getString(groupKey(widgetId), null) == scope(context)) {
            if (prefs.getString(selectionDayKey(widgetId), null) != todayValue) return today
            widgetDate
        } else if (prefs.getString(SELECTION_DAY_KEY, null) == todayValue) {
            prefs.getString(SELECTED_DATE_KEY, null)
        } else {
            null
        }
        return runCatching { LocalDate.parse(date) }.getOrNull() ?: today
    }

    fun selectDate(context: Context, widgetId: Int, date: LocalDate, today: LocalDate = LocalDate.now()) {
        HomeWidgetPlugin.getData(context).edit()
            .putString(dateKey(widgetId), date.toString())
            .putString(selectionDayKey(widgetId), today.toString())
            .putString(groupKey(widgetId), scope(context))
            .putString(SELECTED_DATE_KEY, date.toString())
            .putString(SELECTION_DAY_KEY, today.toString())
            .apply()
    }

    fun forgetWidget(context: Context, widgetId: Int) {
        HomeWidgetPlugin.getData(context).edit()
            .remove(dateKey(widgetId)).remove(groupKey(widgetId))
            .remove(selectionDayKey(widgetId)).apply()
    }

    fun emptyMonth(month: LocalDate, weekStartsOnMonday: Boolean = false): CalendarWidgetMonth =
        calendarWidgetMonthForDisplay(CalendarWidgetMonth(month, emptyList()), weekStartsOnMonday)

    private fun dateKey(widgetId: Int) = "memora_calendar_date_$widgetId"
    private fun selectionDayKey(widgetId: Int) = "memora_calendar_selection_day_$widgetId"
    private fun groupKey(widgetId: Int) = "memora_calendar_group_$widgetId"
    private fun parseColor(value: String): Int =
        runCatching { Color.parseColor(value) }.getOrDefault(Color.GRAY)
}

internal val CalendarWidgetDay.displayEvents: List<CalendarWidgetEvent> get() = buildList {
    holidayName?.let { name ->
        add(CalendarWidgetEvent(
            id = "holiday:$date", occurrence = null, title = name,
            isAllDay = true, color = 0xFFD32F2F.toInt(), textColor = 0xFFFFFFFF.toInt(),
            timeLabel = "", isHoliday = true,
        ))
    }
    addAll(events.sortedWith(calendarWidgetEventOrder))
}

internal fun calendarWidgetEventsForDate(month: CalendarWidgetMonth?, date: LocalDate): List<CalendarWidgetEvent> =
    month?.days?.firstOrNull { it.date == date }?.displayEvents.orEmpty()

internal fun calendarWidgetUpdateText(lastUpdatedAt: String, itineraryLoadError: String): String =
    itineraryLoadError.takeIf { it.isNotBlank() }
        ?: lastUpdatedAt.replace("-", "/").replace("T", " ").take(16)
            .takeIf { it.isNotBlank() }?.let { "最終更新 $it" }.orEmpty()

internal fun calendarWidgetShowUpdateText(width: Int, itineraryLoadError: String): Boolean =
    width >= 220 || itineraryLoadError.isNotBlank()
