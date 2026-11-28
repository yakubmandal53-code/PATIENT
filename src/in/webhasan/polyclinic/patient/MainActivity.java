package in.webhasan.polyclinic.patient;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.view.WindowInsets;
import android.webkit.CookieManager;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public final class MainActivity extends Activity {
    private static final String HOST = "test.webhasan.com";
    private static final String START = "https://" + HOST + "/patient_app.php";
    private WebView web;
    private AlertDialog failure;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        web = new WebView(this);
        web.setBackgroundColor(Color.rgb(247,250,255));
        getWindow().getDecorView().setBackgroundColor(Color.rgb(7,74,69));
        web.setOnApplyWindowInsetsListener((view,insets) -> {
            android.graphics.Insets bars = insets.getInsets(WindowInsets.Type.systemBars()
                | WindowInsets.Type.displayCutout() | WindowInsets.Type.ime());
            view.setPadding(bars.left,bars.top,bars.right,bars.bottom);
            return WindowInsets.CONSUMED;
        });
        if (android.os.Build.VERSION.SDK_INT < 30) {
            web.setOnApplyWindowInsetsListener((view,insets) -> {
                view.setPadding(insets.getSystemWindowInsetLeft(),insets.getSystemWindowInsetTop(),
                    insets.getSystemWindowInsetRight(),insets.getSystemWindowInsetBottom());
                return insets.consumeSystemWindowInsets();
            });
        }
        WebSettings settings = web.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        settings.setCacheMode(WebSettings.LOAD_NO_CACHE);
        CookieManager.getInstance().setAcceptThirdPartyCookies(web,false);
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return !isClinicPage(request.getUrl());
            }
            @Override public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
                if (request.isForMainFrame()) showConnectionError();
            }
            @Override public void onReceivedHttpError(WebView view, WebResourceRequest request, WebResourceResponse response) {
                if (request.isForMainFrame() && (response.getStatusCode() == 404 || response.getStatusCode() >= 500)) {
                    showConnectionError();
                }
            }
        });
        setContentView(web);
        web.loadUrl(START);
    }

    private boolean isClinicPage(Uri uri) {
        return "https".equals(uri.getScheme()) && HOST.equalsIgnoreCase(uri.getHost())
            && (uri.getPort() == -1 || uri.getPort() == 443) && uri.getUserInfo() == null;
    }

    private void showConnectionError() {
        if (isFinishing() || (failure != null && failure.isShowing())) return;
        failure = new AlertDialog.Builder(this)
            .setTitle("Clinic server unavailable")
            .setMessage("Check your connection and verify the Patient App patch is installed on the staging server.")
            .setPositiveButton("Retry",(dialog,which) -> web.loadUrl(START))
            .setNegativeButton("Close",(dialog,which) -> finish())
            .show();
    }

    @Override public void onBackPressed() {
        if (web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }

    @Override protected void onDestroy() {
        if (failure != null) failure.dismiss();
        web.destroy();
        super.onDestroy();
    }
}
