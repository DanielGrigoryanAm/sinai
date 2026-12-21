package com.hiennv.flutter_callkit_incoming

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;

object AppUtils {
    fun getAppIntent(context: Context, action: String? = null, data: Bundle? = null): Intent? {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)?.cloneFilter()
        // S-Kap: NEW_TASK, so the app's own task (its MainActivity, found by
        // component) is brought up. Without it the app opened from
        // TransparentActivity's task, as a second MainActivity with a second
        // Flutter engine beside the first, and both took the call.
        intent?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        intent?.putExtra(FlutterCallkitIncomingPlugin.EXTRA_CALLKIT_CALL_DATA, data)
        intent?.action = action
        return intent
    }

    fun createCircleDrawable(fillColor: Int): GradientDrawable {
        val shape: GradientDrawable = GradientDrawable()
        shape.setShape(GradientDrawable.OVAL)
        shape.setColor(fillColor)
        return shape
    }
}