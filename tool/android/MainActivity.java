package io.github.undead41.mathhub;

import android.Manifest;
import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.WindowInsets;
import android.webkit.PermissionRequest;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;
import android.widget.Toast;

import java.io.IOException;
import java.io.InputStream;
import java.util.Arrays;
import java.util.Collections;

public final class MainActivity extends Activity {
    // Keep the project's HTTPS origin for Supabase, secure camera access and
    // shared room URLs. All MathHUB code and assets come from this signed APK.
    private static final String HOST = "undead41.github.io";
    private static final String BASE = "/MathHUB/";
    private static final String HOME = "https://" + HOST + BASE;
    private static final int CAMERA = 10, PHOTO = 11;
    private WebView page;
    private ValueCallback<Uri[]> photo;
    private PermissionRequest camera;

    private static boolean trusted(Uri url) {
        return "https".equals(url.getScheme()) && HOST.equals(url.getAuthority());
    }

    private static boolean appPage(Uri url) {
        return trusted(url) && (BASE.equals(url.getPath()) ||
                (BASE + "index.html").equals(url.getPath()));
    }

    private static String mime(String path) {
        if (path.endsWith(".html")) return "text/html";
        if (path.endsWith(".wasm")) return "application/wasm";
        if (path.endsWith(".js") || path.endsWith(".mjs")) return "text/javascript";
        if (path.endsWith(".json")) return "application/json";
        if (path.endsWith(".png")) return "image/png";
        if (path.endsWith(".ttf")) return "font/ttf";
        if (path.endsWith(".otf")) return "font/otf";
        if (path.endsWith(".txt")) return "text/plain";
        return "application/octet-stream";
    }

    private final class OfflineClient extends WebViewClient {
        @Override public WebResourceResponse shouldInterceptRequest(
                WebView view, WebResourceRequest request) {
            Uri url = request.getUrl();
            if (!trusted(url) && !request.isForMainFrame()) return null;
            String path = url.getPath();
            if (trusted(url) && path != null && path.startsWith(BASE)
                    && !path.contains("..") && !path.contains("\\")
                    && (!request.isForMainFrame() || appPage(url))) {
                String file = path.equals(BASE) ? "index.html" : path.substring(BASE.length());
                try {
                    InputStream data = getAssets().open("site/" + file);
                    String type = mime(file);
                    return new WebResourceResponse(type, type.startsWith("text/") ? "UTF-8" : null,
                            200, "OK", Collections.singletonMap("Cache-Control", "no-store"), data);
                } catch (IOException ignored) {
                    // Never substitute a different web release for a missing APK asset.
                }
            }
            return new WebResourceResponse("text/plain", "UTF-8", 404, "Not Found", null, null);
        }

        @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
            Uri url = request.getUrl();
            if (appPage(url)) return false;
            if (request.isForMainFrame() && "https".equals(url.getScheme())) {
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, url).addCategory(Intent.CATEGORY_BROWSABLE));
                } catch (ActivityNotFoundException e) {
                    Toast.makeText(MainActivity.this, "Pelayar tidak tersedia.", Toast.LENGTH_SHORT).show();
                }
            }
            return true;
        }
    }

    private final class RoomClient extends WebChromeClient {
        @Override public void onPermissionRequest(PermissionRequest request) {
            if (!trusted(request.getOrigin()) || camera != null ||
                    !Arrays.asList(request.getResources()).contains(PermissionRequest.RESOURCE_VIDEO_CAPTURE)) {
                request.deny();
                return;
            }
            if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
                request.grant(new String[]{PermissionRequest.RESOURCE_VIDEO_CAPTURE});
                return;
            }
            camera = request;
            requestPermissions(new String[]{Manifest.permission.CAMERA}, CAMERA);
        }

        @Override public void onPermissionRequestCanceled(PermissionRequest request) {
            if (camera == request) camera = null;
        }

        @Override public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> callback,
                FileChooserParams params) {
            if (photo != null || view.getUrl() == null || !appPage(Uri.parse(view.getUrl()))) return false;
            Intent pick = new Intent(Intent.ACTION_OPEN_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE).setType("image/*");
            try {
                startActivityForResult(pick, PHOTO);
                photo = callback;
                return true;
            } catch (ActivityNotFoundException e) {
                return false;
            }
        }
    }

    @Override public void onRequestPermissionsResult(int code, String[] names, int[] grants) {
        super.onRequestPermissionsResult(code, names, grants);
        if (code == CAMERA && camera != null) {
            if (grants.length > 0 && grants[0] == PackageManager.PERMISSION_GRANTED)
                camera.grant(new String[]{PermissionRequest.RESOURCE_VIDEO_CAPTURE});
            else camera.deny();
            camera = null;
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (request == PHOTO && photo != null) {
            Uri uri = result == RESULT_OK && data != null ? data.getData() : null;
            photo.onReceiveValue(uri != null && "content".equals(uri.getScheme()) ? new Uri[]{uri} : null);
            photo = null;
        }
    }

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        FrameLayout container = new FrameLayout(this);
        if (Build.VERSION.SDK_INT >= 30) {
            getWindow().setDecorFitsSystemWindows(false);
            container.setOnApplyWindowInsetsListener((v, insets) -> {
                android.graphics.Insets i = insets.getInsets(WindowInsets.Type.systemBars()
                        | WindowInsets.Type.displayCutout() | WindowInsets.Type.ime());
                v.setPadding(i.left, i.top, i.right, i.bottom);
                return WindowInsets.CONSUMED;
            });
        }
        page = new WebView(this);
        page.setBackgroundColor(0xfff8fafd);
        WebSettings settings = page.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        page.setWebViewClient(new OfflineClient());
        page.setWebChromeClient(new RoomClient());
        container.addView(page);
        setContentView(container);
        if (Build.VERSION.SDK_INT >= 33) {
            getOnBackInvokedDispatcher().registerOnBackInvokedCallback(
                    android.window.OnBackInvokedDispatcher.PRIORITY_DEFAULT, this::back);
        }
        page.loadUrl(HOME);
    }

    private void back() {
        if (page.canGoBack()) page.goBack();
        // Dialogs such as Emberlyn live in Flutter, outside WebView history.
        // Keep the current session when Android backgrounds the root task.
        else moveTaskToBack(true);
    }
    @Override public void onBackPressed() { back(); }
    @Override protected void onResume() { super.onResume(); page.onResume(); }
    @Override protected void onPause() { page.onPause(); super.onPause(); }
    @Override protected void onDestroy() {
        if (photo != null) photo.onReceiveValue(null);
        if (camera != null) camera.deny();
        ((FrameLayout) page.getParent()).removeView(page);
        page.destroy();
        super.onDestroy();
    }
}
