package io.github.taka016.memora

import android.app.Application
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.TextView
import es.antonborri.home_widget.HomeWidgetPlugin
import java.io.File
import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class CalendarWidgetSelectedDateTest {
    @Test
    fun `月間ウィジェットの予定欄に選択日をスラッシュ表記で表示する`() {
        val context = RuntimeEnvironment.getApplication()
        val manager = AppWidgetManager.getInstance(context)
        val widgetManager = shadowOf(manager)
        val widgetId = widgetManager.createWidget(AppWidgetProvider::class.java, R.layout.calendar_widget)

        val cache = File(context.cacheDir, "calendar-widget-selected-date.json").apply {
            writeText("""{"cacheScope":"group","months":{"2026-12-01":{"days":[{"date":"2026-12-31","events":[],"rokuyo":"大安"}]}}}""")
        }
        HomeWidgetPlugin.getData(context).edit()
            .putString("memora_widget_calendar_selection_scope", "group")
            .putString("memora_widget_calendar_cache", cache.path)
            .apply()
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).edit()
            .putString("flutter.calendar_display_settings", """{"showRokuyo":true}""")
            .apply()
        CalendarWidgetData.selectDate(context, widgetId, LocalDate.of(2026, 12, 31))

        CalendarWidgetRenderer.update(context, manager, widgetId, forceFull = true)

        val date = widgetManager.getViewFor(widgetId).findViewById<TextView>(R.id.calendar_selected_date)
        assertEquals("12/31(木) 大安", date.text.toString())
    }
}
