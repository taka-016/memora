package io.github.taka016.memora

import android.app.Application
import android.view.View
import android.widget.RemoteViews
import android.widget.TextView
import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class, qualifiers = "mdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class DailyCalendarWidgetHeaderTest {
    @Test
    fun `横幅2ブロックの日別予定ウィジェットで月日と曜日と六曜が省略されない`() {
        val context = RuntimeEnvironment.getApplication()
        val day = CalendarWidgetDay(LocalDate.of(2026, 12, 31), emptyList(), rokuyo = "大安")
        val label = calendarWidgetDateLabel("12月31日(木)", day, CalendarWidgetDisplaySettings(showRokuyo = true))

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
            assertEquals("幅 ${width}dp の日付", "12月31日(木) 大安", date.text.toString())
            assertEquals("幅 ${width}dp の省略文字数", 0, date.layout.getEllipsisCount(0))
        }
    }
}
