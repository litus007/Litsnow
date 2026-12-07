package cat.litsnow.web;

import android.Manifest;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.graphics.drawable.GradientDrawable;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.webkit.PermissionRequest;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;

/** Full-screen WebView shell around the hosted Litsnow web client (personal sideload build). */
public class MainActivity extends Activity {
    private static final String PREFS_NAME = "litsnow";
    private static final String KEY_SERVER_URL = "server_url";

    private WebView webView;
    private SharedPreferences preferences;
    private AlertDialog serverDialog;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);

        preferences = getSharedPreferences(PREFS_NAME, MODE_PRIVATE);

        webView = new WebView(this);

        FrameLayout root = new FrameLayout(this);
        root.addView(webView, new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT));
        root.addView(buildServerButton(), buildServerButtonParams());
        setContentView(root);

        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setMediaPlaybackRequiresUserGesture(false);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        settings.setJavaScriptCanOpenWindowsAutomatically(false);

        webView.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri uri = request.getUrl();
                String appHost = Uri.parse(configuredUrl()).getHost();
                String host = uri.getHost();
                if (appHost != null && appHost.equalsIgnoreCase(host)) {
                    return false;
                }
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, uri));
                } catch (RuntimeException ignored) {
                    // No browser available; keep the current page.
                }
                return true;
            }

            @Override
            public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
                super.onReceivedError(view, request, error);
                if (!request.isForMainFrame()) {
                    return;
                }
                // A sleeping or unreachable server otherwise looks like a blank screen.
                Toast.makeText(MainActivity.this, R.string.server_unreachable, Toast.LENGTH_LONG).show();
            }
        });

        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onPermissionRequest(final PermissionRequest request) {
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        request.grant(request.getResources());
                    }
                });
            }
        });

        if (Build.VERSION.SDK_INT >= 23
                && checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[] { Manifest.permission.RECORD_AUDIO }, 7001);
        }

        applyImmersiveMode();

        // Straight into the client: the compiled-in origin is used until one is saved.
        webView.loadUrl(configuredUrl());
    }

    /** Small overlay button that opens the server settings from anywhere in the app. */
    private View buildServerButton() {
        TextView button = new TextView(this);
        button.setText("\u2699");
        button.setTextSize(20);
        button.setTextColor(0xFFFFFFFF);
        button.setGravity(Gravity.CENTER);
        button.setAlpha(0.55f);
        button.setContentDescription(getString(R.string.server_button));
        button.setClickable(true);
        button.setFocusable(true);

        float density = getResources().getDisplayMetrics().density;
        GradientDrawable background = new GradientDrawable();
        background.setColor(0x99000000);
        background.setCornerRadius(20 * density);
        button.setBackground(background);
        button.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showServerDialog(true);
            }
        });
        return button;
    }

    private FrameLayout.LayoutParams buildServerButtonParams() {
        int size = (int) (40 * getResources().getDisplayMetrics().density);
        int margin = (int) (8 * getResources().getDisplayMetrics().density);
        FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(size, size);
        params.gravity = Gravity.BOTTOM | Gravity.END;
        params.setMargins(margin, margin, margin, margin);
        return params;
    }

    /** Saved server address, falling back to the value compiled into the APK. */
    private String configuredUrl() {
        String saved = preferences == null ? null : preferences.getString(KEY_SERVER_URL, "");
        if (saved != null && saved.length() > 0) {
            return saved;
        }
        return getString(R.string.app_url);
    }

    /**
     * @param offerExit true to offer an explicit way out of the app.
     */
    private void showServerDialog(boolean offerExit) {
        if (serverDialog != null && serverDialog.isShowing()) {
            return;
        }

        final EditText input = new EditText(this);
        input.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
        input.setText(configuredUrl());
        input.setSingleLine(true);
        input.setSelectAllOnFocus(true);

        int padding = (int) (16 * getResources().getDisplayMetrics().density);
        FrameLayout container = new FrameLayout(this);
        container.setPadding(padding, padding / 2, padding, 0);
        container.addView(input, new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT));

        AlertDialog.Builder builder = new AlertDialog.Builder(this)
                .setTitle(R.string.server_dialog_title)
                .setMessage(R.string.server_dialog_message)
                .setView(container)
                .setCancelable(true)
                .setPositiveButton(R.string.server_save, new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        applyServerUrl(input.getText().toString());
                    }
                })
                .setNegativeButton(R.string.server_cancel,
                        new DialogInterface.OnClickListener() {
                            @Override
                            public void onClick(DialogInterface dialog, int which) {
                                // Nothing to undo: the page keeps running with its origin.
                            }
                        });

        if (offerExit) {
            builder.setNeutralButton(R.string.server_exit, new DialogInterface.OnClickListener() {
                @Override
                public void onClick(DialogInterface dialog, int which) {
                    finish();
                }
            });
        }

        serverDialog = builder.create();
        serverDialog.show();
    }

    private void applyServerUrl(String rawValue) {
        String candidate = rawValue == null ? "" : rawValue.trim();
        if (candidate.length() == 0) {
            toastAndReopen();
            return;
        }
        if (!candidate.startsWith("http://") && !candidate.startsWith("https://")) {
            candidate = "https://" + candidate;
        }
        Uri parsed = Uri.parse(candidate);
        if (parsed.getHost() == null || parsed.getHost().length() == 0) {
            toastAndReopen();
            return;
        }
        if (parsed.getPath() != null && parsed.getPath().length() > 1) {
            // Keep only the origin: the client routes everything from the root.
            String origin = parsed.getScheme() + "://" + parsed.getHost()
                    + (parsed.getPort() > 0 ? ":" + parsed.getPort() : "");
            candidate = origin;
        }
        preferences.edit().putString(KEY_SERVER_URL, candidate).apply();
        Toast.makeText(this, R.string.server_changed, Toast.LENGTH_SHORT).show();
        webView.loadUrl(candidate);
    }

    private void toastAndReopen() {
        Toast.makeText(this, R.string.server_invalid, Toast.LENGTH_LONG).show();
        showServerDialog(false);
    }

    private void applyImmersiveMode() {
        getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                        | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                        | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                        | View.SYSTEM_UI_FLAG_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) {
            applyImmersiveMode();
        }
    }

    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) {
            webView.goBack();
            return;
        }
        // At the browser root, back opens the server settings instead of closing blindly.
        showServerDialog(true);
    }

    @Override
    protected void onPause() {
        if (webView != null) {
            webView.onPause();
        }
        super.onPause();
    }

    @Override
    protected void onDestroy() {
        if (serverDialog != null && serverDialog.isShowing()) {
            serverDialog.dismiss();
        }
        if (webView != null) {
            webView.destroy();
            webView = null;
        }
        super.onDestroy();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (webView != null) {
            webView.onResume();
        }
    }
}
