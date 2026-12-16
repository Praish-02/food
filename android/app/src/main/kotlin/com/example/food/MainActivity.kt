package com.example.food

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Two kinds, so that offers can be switched off in the phone's settings
        // without the orders. Django uses the same names.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)
            // With sound and on top of the screen.
            manager.createNotificationChannel(
                NotificationChannel("orders", "Your orders", NotificationManager.IMPORTANCE_HIGH)
            )
            // With sound, but only in the list at the top.
            manager.createNotificationChannel(
                NotificationChannel("announcements", "Offers and wishes", NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
    }
}
