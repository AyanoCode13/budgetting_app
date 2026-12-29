package com.budgeting.budget_planner

import android.app.ActivityManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val oauthChannel = "budget_planner/oauth"
    private var oauthResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, oauthChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "launch" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.error("bad_args", "Missing url", null)
                            return@setMethodCallHandler
                        }
                        launchOAuthUrl(url)
                        result.success(true)
                    }
                    "bringToFront" -> {
                        bringAppToFront()
                        result.success(true)
                    }
                    "open" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.error("bad_args", "Missing url", null)
                            return@setMethodCallHandler
                        }
                        // Cancel any previous waiter.
                        oauthResult?.success(null)
                        oauthResult = result
                        launchOAuthUrl(url)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleOauthIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleOauthIntent(intent)
    }

    /**
     * Prefer a Custom Tab (Chrome / Brave / etc.) without depending on
     * androidx.browser — set the legacy SESSION extra so supporting browsers
     * open an in-app tab. FLAG_ACTIVITY_NO_HISTORY helps drop the tab when
     * Budget is brought forward after the loopback callback.
     */
    private fun launchOAuthUrl(url: String) {
        val uri = Uri.parse(url)
        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            // SESSION binder must go through Bundle.putBinder (not Intent.putExtra).
            val extras = Bundle()
            extras.putBinder(CUSTOM_TABS_SESSION, null)
            putExtras(extras)
            putExtra(CUSTOM_TABS_TITLE_VISIBILITY, 1)
            putExtra(CUSTOM_TABS_ENABLE_URLBAR_HIDING, true)
            addFlags(Intent.FLAG_ACTIVITY_NO_HISTORY)
            preferredCustomTabsPackage()?.let { setPackage(it) }
        }
        try {
            startActivity(intent)
        } catch (_: Exception) {
            startActivity(
                Intent(Intent.ACTION_VIEW, uri).addFlags(Intent.FLAG_ACTIVITY_NO_HISTORY),
            )
        }
    }

    private fun preferredCustomTabsPackage(): String? {
        val pm = packageManager
        val candidates = listOf(
            "com.android.chrome",
            "com.chrome.beta",
            "com.chrome.dev",
            "com.brave.browser",
            "org.mozilla.firefox",
            "com.microsoft.emmx",
        )
        for (pkg in candidates) {
            try {
                pm.getPackageInfo(pkg, 0)
                return pkg
            } catch (_: PackageManager.NameNotFoundException) {
                // try next
            }
        }
        return null
    }

    private fun bringAppToFront() {
        try {
            val am = getSystemService(ACTIVITY_SERVICE) as ActivityManager
            @Suppress("DEPRECATION")
            am.moveTaskToFront(taskId, 0)
        } catch (_: Exception) {
            // Fall through to activity flags.
        }
        val intent = Intent(this, MainActivity::class.java).apply {
            addFlags(
                Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP,
            )
        }
        startActivity(intent)
    }

    private fun handleOauthIntent(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme != "http" && data.scheme != "https") return
        if (data.host != "localhost" && data.host != "127.0.0.1") return
        val path = data.path ?: return
        if (!path.startsWith("/auth/callback")) return

        val verifier = data.getQueryParameter("neon_auth_session_verifier")
        val pending = oauthResult
        oauthResult = null
        if (pending != null) {
            pending.success(verifier)
        }
        bringAppToFront()
    }

    companion object {
        // androidx.browser / support library Custom Tabs extras (string form
        // so we don't need the Maven artifact behind corporate SSL proxies).
        private const val CUSTOM_TABS_SESSION =
            "android.support.customtabs.extra.SESSION"
        private const val CUSTOM_TABS_TITLE_VISIBILITY =
            "android.support.customtabs.extra.TITLE_VISIBILITY"
        private const val CUSTOM_TABS_ENABLE_URLBAR_HIDING =
            "android.support.customtabs.extra.ENABLE_URLBAR_HIDING"
    }
}
