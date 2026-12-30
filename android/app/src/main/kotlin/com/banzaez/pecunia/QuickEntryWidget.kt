package com.banzaez.pecunia

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class QuickEntryWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = RemoteViews(context.packageName, R.layout.quick_entry)
        for ((view, type) in listOf(R.id.expense to "expense", R.id.income to "income")) {
            val intent = Intent(context, MainActivity::class.java)
                .setAction("com.banzaez.pecunia.quick.$type")
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            views.setOnClickPendingIntent(view, PendingIntent.getActivity(
                context, view, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            ))
        }
        manager.updateAppWidget(ids, views)
    }
}
