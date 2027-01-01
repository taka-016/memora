package io.github.taka016.memora

import android.app.AlarmManager
import android.app.Application
import android.appwidget.AppWidgetManager
import android.content.Intent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class CalendarWidgetDateRolloverTest {
    @Test
    fun `キャッシュ公開による再描画で配信待ちの日付変更アラームを置き換えない`() {
        val context = RuntimeEnvironment.getApplication()
        val manager = AppWidgetManager.getInstance(context)
        val widgetId = shadowOf(manager).createWidget(CalendarWidgetReceiver::class.java, R.layout.calendar_widget)
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        val alarms = shadowOf(alarmManager)
        AndroidWidgetUpdateFallbackReceiver().onReceive(context, Intent(Intent.ACTION_TIMEZONE_CHANGED))
        val dateChange = alarms.scheduledAlarms.single { it.type == AlarmManager.RTC_WAKEUP }
        val dueAt = System.currentTimeMillis() - 1
        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, dueAt, requireNotNull(dateChange.operation))

        CalendarWidgetReceiver().receive(context, Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(widgetId))
            putExtra(HomeWidgetPlugin.TRIGGERED_FROM_HOME_WIDGET, true)
        })

        assertEquals(dueAt, alarms.scheduledAlarms.single { it.type == AlarmManager.RTC_WAKEUP }.triggerAtTime)
    }

    @Test
    fun `タイムゾーン変更時に全対象を再描画して次の現地日付変更を予約する`() {
        val context = RuntimeEnvironment.getApplication()
        val manager = shadowOf(AppWidgetManager.getInstance(context))
        val monthly = manager.createWidget(CalendarWidgetReceiver::class.java, R.layout.calendar_widget)
        val daily = manager.createWidget(DailyCalendarDarkWidgetReceiver::class.java, R.layout.daily_calendar_widget_dark)
        val zone = ZoneId.systemDefault()
        val nextDay = LocalDate.now(zone).plusDays(1).atStartOfDay(zone).toInstant().toEpochMilli()

        AndroidWidgetUpdateFallbackReceiver().onReceive(context, Intent(Intent.ACTION_TIMEZONE_CHANGED))

        val alarms = shadowOf(context.getSystemService(AlarmManager::class.java)).scheduledAlarms
        assertEquals(listOf(nextDay), alarms.filter { it.type == AlarmManager.RTC_WAKEUP }.map { it.triggerAtTime })
        val updates = shadowOf(context).broadcastIntents.filter {
            it.action == AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }
        assertEquals(setOf(monthly, daily), updates.flatMap {
            it.getIntArrayExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS)?.toList().orEmpty()
        }.toSet())
    }

    @Test
    fun `同日の選択はウィジェットごとに保持し翌日は共通の選択も今日に戻る`() {
        val context = RuntimeEnvironment.getApplication()
        val today = LocalDate.now()
        val first = today.plusDays(3)
        val second = today.plusDays(5)
        HomeWidgetPlugin.getData(context).edit()
            .putString("memora_widget_calendar_selection_scope", "group")
            .apply()

        CalendarWidgetData.selectDate(context, 1, first)
        CalendarWidgetData.selectDate(context, 2, second)
        assertEquals(first, CalendarWidgetData.selectedDate(context, 1))
        assertEquals(second, CalendarWidgetData.selectedDate(context, 2))
        assertEquals(second, CalendarWidgetData.selectedDate(context, 3))

        HomeWidgetPlugin.getData(context).edit()
            .putString("memora_calendar_selection_day_1", today.minusDays(1).toString())
            .putString("memora_widget_calendar_selection_day", today.minusDays(1).toString())
            .apply()
        assertEquals(today, CalendarWidgetData.selectedDate(context, 1))
        assertEquals(today, CalendarWidgetData.selectedDate(context, 3))
    }
}
