package com.fadseclab.apps

import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/**
 * Native Android boundary for the store. Flutter never touches package
 * manager or PackageInstaller APIs directly.
 */
class PackageBridge(private val context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "com.fadseclab.apps/packages"
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "deviceAbis" -> result.success(Build.SUPPORTED_ABIS.toList())
            "installedVersions" -> installedVersions(call, result)
            "canInstallPackages" -> result.success(canInstallPackages())
            "openInstallSettings" -> openInstallSettings(result)
            "inspectApk" -> inspectApk(call, result)
            "installApk" -> installApk(call, result)
            "uninstallApp" -> uninstallApp(call, result)
            "launchApp" -> launchApp(call, result)
            "startDownloadNotification" -> downloadNotification(call, result, start = true)
            "updateDownloadNotification" -> downloadNotification(call, result, start = false)
            "stopDownloadNotification" -> stopDownloadNotification(result)
            else -> result.notImplemented()
        }
    }

    private fun installedVersions(call: MethodCall, result: MethodChannel.Result) {
        val packages = call.argument<List<String>>("packages") ?: emptyList()
        runAsync(result) {
            val out = HashMap<String, Map<String, Any?>>()
            for (pkg in packages) {
                if (pkg.isBlank()) continue
                try {
                    @Suppress("DEPRECATION")
                    val info = context.packageManager.getPackageInfo(pkg, 0)
                    val applicationInfo = context.packageManager.getApplicationInfo(pkg, 0)
                    val label = context.packageManager.getApplicationLabel(applicationInfo).toString()
                    out[pkg] = mapOf(
                        "packageName" to pkg,
                        "versionCode" to versionCode(info),
                        "versionName" to (info.versionName ?: ""),
                        "label" to label,
                    )
                } catch (_: PackageManager.NameNotFoundException) {
                    // Not installed; omitted from the map.
                }
            }
            out
        }
    }

    private fun canInstallPackages(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.packageManager.canRequestPackageInstalls()
        } else {
            true
        }
    }

    private fun openInstallSettings(result: MethodChannel.Result) {
        try {
            val intent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${context.packageName}"),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            result.success(true)
        } catch (_: Exception) {
            try {
                val fallback = Intent(Settings.ACTION_MANAGE_APPLICATIONS_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(fallback)
                result.success(true)
            } catch (error: Exception) {
                result.error("settings_unavailable", error.message, null)
            }
        }
    }

    private fun inspectApk(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path.isNullOrBlank()) {
            result.error("invalid_path", "APK path is required.", null)
            return
        }
        runAsync(result) {
            inspect(File(path)).toMap()
        }
    }

    private fun installApk(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val expectedPackage = call.argument<String>("packageName")
        val expectedVersionCode = call.argument<Number>("versionCode")?.toLong() ?: 0L
        val expectedSha256 = normalizeHex(call.argument<String>("sha256"))
        val expectedSigner = normalizeHex(call.argument<String>("signerSha256"))

        if (path.isNullOrBlank()) {
            result.error("invalid_path", "APK path is required.", null)
            return
        }
        if (!canInstallPackages()) {
            result.error("install_permission", "Install permission is not granted.", null)
            return
        }

        runAsync(result) {
            val file = secureFile(path)
            if (!file.exists() || file.length() <= 0L) {
                throw IllegalStateException("Downloaded APK is missing or empty.")
            }
            if (expectedSha256 != null) {
                val actual = sha256(file.readBytes())
                if (!actual.equals(expectedSha256, ignoreCase = true)) {
                    throw SecurityException("APK checksum does not match the manifest.")
                }
            }

            val apk = inspect(file)
            if (!expectedPackage.isNullOrBlank() && apk.packageName != expectedPackage) {
                throw SecurityException("APK package does not match the catalog entry.")
            }
            if (expectedVersionCode > 0 && apk.versionCode < expectedVersionCode) {
                throw SecurityException("APK version is older than the catalog entry.")
            }
            if (expectedSigner != null) {
                val actualSigner = apk.signerSha256
                    ?: throw SecurityException("APK has no signing certificate.")
                if (!actualSigner.equals(expectedSigner, ignoreCase = true)) {
                    throw SecurityException("APK signing certificate does not match the pinned certificate.")
                }
            }

            val installer = context.packageManager.packageInstaller
            val params = PackageInstaller.SessionParams(
                PackageInstaller.SessionParams.MODE_FULL_INSTALL,
            ).apply {
                setAppPackageName(apk.packageName)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    setPackageSource(PackageInstaller.PACKAGE_SOURCE_STORE)
                }
            }

            val sessionId = installer.createSession(params)
            try {
                installer.openSession(sessionId).use { session ->
                    session.openWrite("base.apk", 0, file.length()).use { output ->
                        file.inputStream().use { input -> input.copyTo(output) }
                        session.fsync(output)
                    }
                    val intent = Intent(context, InstallResultReceiver::class.java)
                        .putExtra("packageName", apk.packageName)
                        .putExtra("sessionId", sessionId)
                    val flags = PendingIntentFlags.forSession()
                    val pendingIntent = android.app.PendingIntent.getBroadcast(
                        context,
                        sessionId,
                        intent,
                        flags,
                    )
                    session.commit(pendingIntent.intentSender)
                }
            } catch (error: Throwable) {
                runCatching { installer.abandonSession(sessionId) }
                throw error
            }
            true
        }
    }

    private fun uninstallApp(call: MethodCall, result: MethodChannel.Result) {
        val packageName = call.argument<String>("packageName")
        if (packageName.isNullOrBlank()) {
            result.error("invalid_package", "Package name is required.", null)
            return
        }
        runAsync(result) {
            val intent = Intent(context, InstallResultReceiver::class.java)
                .putExtra("packageName", packageName)
            val pendingIntent = android.app.PendingIntent.getBroadcast(
                context,
                packageName.hashCode(),
                intent,
                PendingIntentFlags.forSession(),
            )
            context.packageManager.packageInstaller.uninstall(
                packageName,
                pendingIntent.intentSender,
            )
            true
        }
    }

    private fun downloadNotification(
        call: MethodCall,
        result: MethodChannel.Result,
        start: Boolean,
    ) {
        val title = call.argument<String>("title") ?: "FadStore"
        val text = call.argument<String>("text") ?: ""
        val progress = call.argument<Int>("progress") ?: -1
        try {
            val intent = DownloadNotificationService.intent(context, title, text, progress)
            if (start) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            result.success(true)
        } catch (error: Exception) {
            result.error("notification_failed", error.message, null)
        }
    }

    private fun stopDownloadNotification(result: MethodChannel.Result) {
        try {
            val intent = Intent(context, DownloadNotificationService::class.java)
                .setAction(DownloadNotificationService.ACTION_STOP)
            context.startService(intent)
            result.success(true)
        } catch (error: Exception) {
            result.error("notification_failed", error.message, null)
        }
    }

    private fun launchApp(call: MethodCall, result: MethodChannel.Result) {
        val packageName = call.argument<String>("packageName")
        if (packageName.isNullOrBlank()) {
            result.error("invalid_package", "Package name is required.", null)
            return
        }
        try {
            val intent = context.packageManager.getLaunchIntentForPackage(packageName)
                ?: throw IllegalStateException("App has no launch intent.")
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            result.success(true)
        } catch (error: Exception) {
            result.error("launch_failed", error.message, null)
        }
    }

    private data class ApkInfo(
        val packageName: String,
        val versionCode: Long,
        val versionName: String,
        val signerSha256: String?,
        val sizeBytes: Long,
    ) {
        fun toMap(): Map<String, Any?> = mapOf(
            "packageName" to packageName,
            "versionCode" to versionCode,
            "versionName" to versionName,
            "signerSha256" to signerSha256,
            "sizeBytes" to sizeBytes,
        )
    }

    @Suppress("DEPRECATION")
    private fun inspect(file: File): ApkInfo {
        if (!file.exists()) throw IllegalStateException("APK does not exist.")
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        val info = context.packageManager.getPackageArchiveInfo(file.absolutePath, flags)
            ?: throw IllegalStateException("Could not read the APK.")

        val signer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.signingInfo?.apkContentsSigners?.firstOrNull()
        } else {
            info.signatures?.firstOrNull()
        }

        return ApkInfo(
            packageName = info.packageName,
            versionCode = versionCode(info),
            versionName = info.versionName ?: "",
            signerSha256 = signer?.let { sha256(it.toByteArray()) },
            sizeBytes = file.length(),
        )
    }

    private fun secureFile(path: String): File {
        val file = File(path).canonicalFile
        val allowedRoots = listOf(
            context.cacheDir.canonicalFile,
            context.filesDir.canonicalFile,
            context.externalCacheDir?.canonicalFile,
        ).filterNotNull()
        val allowed = allowedRoots.any { root ->
            file.path == root.path || file.path.startsWith(root.path + File.separator)
        }
        if (!allowed) {
            throw SecurityException("APK path is outside the app's private storage.")
        }
        if (!file.name.lowercase().endsWith(".apk")) {
            throw SecurityException("File is not an APK.")
        }
        return file
    }

    private fun versionCode(info: android.content.pm.PackageInfo): Long {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }
    }

    private fun normalizeHex(value: String?): String? {
        if (value.isNullOrBlank()) return null
        return value
            .replace("sha256:", "", ignoreCase = true)
            .replace(":", "")
            .replace(" ", "")
            .lowercase()
    }

    private fun sha256(bytes: ByteArray): String {
        return MessageDigest.getInstance("SHA-256")
            .digest(bytes)
            .joinToString("") { "%02x".format(it) }
    }

    private fun runAsync(
        result: MethodChannel.Result,
        block: () -> Any?,
    ) {
        Thread {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (error: Throwable) {
                Log.e("PackageBridge", "Native package operation failed", error)
                mainHandler.post {
                    result.error(
                        "package_error",
                        error.message ?: "Package operation failed.",
                        error.javaClass.simpleName,
                    )
                }
            }
        }.apply { name = "fadstore-package-bridge" }.start()
    }

    private object PendingIntentFlags {
        fun forSession(): Int {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                android.app.PendingIntent.FLAG_UPDATE_CURRENT or
                    android.app.PendingIntent.FLAG_MUTABLE
            } else {
                android.app.PendingIntent.FLAG_UPDATE_CURRENT
            }
        }
    }
}
