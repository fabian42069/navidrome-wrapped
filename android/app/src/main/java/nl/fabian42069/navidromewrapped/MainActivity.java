package nl.fabian42069.navidromewrapped;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Base64;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Toast;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

/** Shows the Navidrome Wrapped page (assets/index.html) in a WebView. */
public class MainActivity extends Activity {
    private static final String ORIGIN = "https://navidrome-wrapped.app/";
    private static final int REQ_SAVE_IMAGE = 1;

    private WebView web;
    private byte[] pendingImage;
    private final Handler ui = new Handler(Looper.getMainLooper());

    private boolean dutch() {
        return Locale.getDefault().getLanguage().equals("nl");
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        web = new WebView(this);
        web.setBackgroundColor(0xFF181926);
        setContentView(web);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        // The page has an https origin; a Navidrome server at home is often http://.
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);

        web.addJavascriptInterface(new Bridge(), "WrappedApp");
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                try { startActivity(new Intent(Intent.ACTION_VIEW, request.getUrl())); } catch (Exception ignored) { }
                return true;
            }
        });

        if (savedInstanceState != null) {
            web.restoreState(savedInstanceState);
        } else {
            web.loadDataWithBaseURL(ORIGIN, readAsset("index.html"), "text/html", "utf-8", null);
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle outState) {
        super.onSaveInstanceState(outState);
        web.saveState(outState);
    }

    private String readAsset(String name) {
        try (InputStream in = getAssets().open(name)) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buf = new byte[16384];
            int n;
            while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
            return out.toString(StandardCharsets.UTF_8.name());
        } catch (Exception e) {
            return "<p>Could not load the app.</p>";
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQ_SAVE_IMAGE) return;
        byte[] img = pendingImage;
        pendingImage = null;
        if (resultCode != RESULT_OK || data == null || data.getData() == null || img == null) return;
        try (OutputStream out = getContentResolver().openOutputStream(data.getData(), "w")) {
            out.write(img);
            Toast.makeText(this, dutch() ? "Afbeelding opgeslagen" : "Image saved", Toast.LENGTH_SHORT).show();
        } catch (Exception e) {
            Toast.makeText(this, dutch() ? "Opslaan mislukt" : "Saving failed", Toast.LENGTH_LONG).show();
        }
    }

    @Override
    public void onBackPressed() {
        if (web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }

    /** Called from the page as window.WrappedApp. */
    private class Bridge {
        /** Saves the summary image: the user picks where (no storage permission needed). */
        @JavascriptInterface
        public void savePng(final String name, final String base64) {
            final byte[] bytes;
            try { bytes = Base64.decode(base64, Base64.DEFAULT); } catch (Exception e) { return; }
            ui.post(() -> {
                pendingImage = bytes;
                Intent i = new Intent(Intent.ACTION_CREATE_DOCUMENT);
                i.addCategory(Intent.CATEGORY_OPENABLE);
                i.setType("image/png");
                i.putExtra(Intent.EXTRA_TITLE, name);
                try { startActivityForResult(i, REQ_SAVE_IMAGE); }
                catch (Exception e) { pendingImage = null; }
            });
        }
    }
}
