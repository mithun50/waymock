package com.mithun.waymock

import android.app.AppOpsManager
import android.content.Context
import android.os.Build
import android.os.Process

/** Whether Android currently lets this app supply mock locations. */
object MockPermission {

    /**
     * True when Waymock is the selected mock location app (Developer options →
     * Select mock location app). This is the app-op Android enforces on every
     * mock push, so it is the single source of truth for "can we mock".
     */
    fun isAllowed(context: Context): Boolean = try {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_MOCK_LOCATION, Process.myUid(), context.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_MOCK_LOCATION, Process.myUid(), context.packageName
            )
        }
        mode == AppOpsManager.MODE_ALLOWED
    } catch (e: Exception) {
        false
    }
}
