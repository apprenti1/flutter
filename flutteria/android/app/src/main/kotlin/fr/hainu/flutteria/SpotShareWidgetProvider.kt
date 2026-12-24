package fr.hainu.flutteria

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Widget d'écran d'accueil SpotShare.
 *
 * L'app (Dart, core/home_widget/) enregistre les valeurs avec le paquet
 * home_widget puis demande une mise à jour : Android appelle alors onUpdate,
 * qui remplit le layout res/layout/spotshare_widget.xml.
 * Chaque zone touchable ouvre l'app avec un lien spotshare://widget/<action>,
 * traduit en route go_router par widgetUriToRoute (home_widget_data.dart).
 */
class SpotShareWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        // Mêmes clés que HomeWidgetKeys côté Dart
        val messages = readInt(widgetData, "unreadMessages")
        val notifications = readInt(widgetData, "unreadNotifications")
        val lastText = widgetData.getString("lastText", null)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.spotshare_widget).apply {
                showCount(this, R.id.widget_messages_count, messages)
                showCount(this, R.id.widget_notifications_count, notifications)
                setTextViewText(
                    R.id.widget_last,
                    if (lastText.isNullOrBlank()) context.getString(R.string.widget_empty) else lastText,
                )
                setOnClickPendingIntent(R.id.widget_root, open(context, "open"))
                setOnClickPendingIntent(R.id.widget_publish, open(context, "create"))
                setOnClickPendingIntent(R.id.widget_messages, open(context, "messages"))
                setOnClickPendingIntent(R.id.widget_notifications, open(context, "notifications"))
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    /** Pastille rouge : cachée à 0, « 99+ » au-delà de 99. */
    private fun showCount(views: RemoteViews, viewId: Int, count: Int) {
        views.setViewVisibility(viewId, if (count > 0) View.VISIBLE else View.GONE)
        views.setTextViewText(viewId, if (count > 99) "99+" else count.toString())
    }

    /** Ouvre MainActivity avec le lien spotshare://widget/<action>. */
    private fun open(context: Context, action: String) =
        HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("spotshare://widget/$action"),
        )

    /** Dart enregistre les entiers en Int ou en Long selon leur taille. */
    private fun readInt(prefs: SharedPreferences, key: String): Int =
        (prefs.all[key] as? Number)?.toInt() ?: 0
}
