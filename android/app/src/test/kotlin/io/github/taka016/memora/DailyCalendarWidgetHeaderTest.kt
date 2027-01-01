package io.github.taka016.memora

import android.app.Application
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import android.widget.TextView
import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class, qualifiers = "mdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class DailyCalendarWidgetHeaderTest {
    @Test
    @Config(sdk = [25])
    @GraphicsMode(GraphicsMode.Mode.LEGACY)
    fun `Android 7でも日付をスラッシュ表記と固定の文字サイズで表示する`() {
        val context = RuntimeEnvironment.getApplication()
        val manager = AppWidgetManager.getInstance(context)
        val widgetManager = shadowOf(manager)
        val widgetId = widgetManager.createWidget(AppWidgetProvider::class.java, R.layout.daily_calendar_widget)

        CalendarWidgetData.selectDate(context, widgetId, LocalDate.of(2026, 12, 31))

        for ((width, dateId, size) in listOf(
            Triple(110, R.id.daily_compact_date, 14f),
            Triple(220, R.id.calendar_selected_date, 18f),
        )) {
            manager.updateAppWidgetOptions(widgetId, Bundle().apply {
                putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, width)
                putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, width)
            })
            DailyCalendarWidgetRenderer.update(context, manager, widgetId)

            val date = widgetManager.getViewFor(widgetId).findViewById<TextView>(dateId)
            assertEquals("12/31(木)", date.text.toString())
            assertEquals("幅 ${width}dp の文字サイズ", size, date.textSize, 0.01f)
        }
    }

    @Test
    fun `横幅2ブロックでも日付の文字サイズを維持して六曜まで表示する`() {
        val context = RuntimeEnvironment.getApplication()
        val day = CalendarWidgetDay(LocalDate.of(2026, 12, 31), emptyList(), rokuyo = "大安")
        val label = calendarWidgetDateLabel("12/31(木)", day, CalendarWidgetDisplaySettings(showRokuyo = true))

        for ((width, compact) in listOf(110 to true, 220 to false, 250 to false)) {
            val dateId = if (compact) R.id.daily_compact_date else R.id.calendar_selected_date
            val widget = RemoteViews(context.packageName, R.layout.daily_calendar_widget).apply {
                setTextViewText(dateId, label)
                setViewVisibility(R.id.daily_compact_header, if (compact) View.VISIBLE else View.GONE)
                setViewVisibility(R.id.calendar_selected_date, if (compact) View.GONE else View.VISIBLE)
            }.apply(context, null)
            widget.measure(
                View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(280, View.MeasureSpec.EXACTLY),
            )
            widget.layout(0, 0, widget.measuredWidth, widget.measuredHeight)

            val date = widget.findViewById<TextView>(dateId)
            assertEquals("幅 ${width}dp の日付", "12/31(木) 大安", date.text.toString())
            assertEquals("幅 ${width}dp の文字サイズ", if (compact) 14f else 18f, date.textSize, 0.01f)
            assertEquals("幅 ${width}dp の省略文字数", 0, date.layout.getEllipsisCount(0))
            if (!compact) {
                val today = widget.findViewById<TextView>(R.id.calendar_today)
                assertEquals("幅 ${width}dp の今日ボタンの行数", 1, today.layout.lineCount)
            }
        }
    }
}
