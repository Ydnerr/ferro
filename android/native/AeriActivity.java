package app.aerimusic.android;

import android.app.*;
import android.content.*;
import android.database.Cursor;
import android.graphics.Color;
import android.graphics.Rect;
import android.graphics.drawable.GradientDrawable;
import android.net.*;
import android.os.*;
import android.provider.OpenableColumns;
import android.system.Os;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.*;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.webkit.*;
import android.widget.*;
import java.io.*;
import java.util.concurrent.*;
import org.json.*;

public final class AeriActivity extends NativeActivity {
    // 0 = text changed, 1 = submit, 2 = closed/unfocused
    static native void nativeTextInput(int event, String text);
    private final Object serial = new Object();
    private volatile ArrayBlockingQueue<String> pending;
    private Dialog browser;
    private Dialog inputDialog;
    private EditText nativeInput;
    private boolean nativeUpdating;
    private boolean nativeSubmitted;
    private boolean kbWasVisible;
    private ViewTreeObserver.OnGlobalLayoutListener kbListener;
    private final ExecutorService copies = Executors.newSingleThreadExecutor();

    @Override public void onCreate(Bundle state) {
        try {
            Os.setenv("HOME", getFilesDir().getAbsolutePath(), true);
            Os.setenv("YTM_DATA_DIR", getFilesDir().getAbsolutePath(), true);
            Os.setenv("TMPDIR", getCacheDir().getAbsolutePath(), true);
            Os.setenv("RUST_MIN_STACK", "16777216", true);
            // Aeri's own server: not Ferro's to use. LRCLIB, Unison and YouTube Music are asked.
            Os.setenv("YTM_LYRICS_SERVER", "off", true);
            File music = getExternalFilesDir(Environment.DIRECTORY_MUSIC);
            if (music != null) Os.setenv("YTM_MUSIC_DIR", music.getAbsolutePath(), true);
        } catch (android.system.ErrnoException e) { throw new IllegalStateException(e); }
        // Copies of what was picked in the last run, which is over: every one is a process of its own.
        File[] picked = getCacheDir().listFiles((in, name) -> name.matches("[0-9a-f-]{36}"));
        if (picked != null) for (File dir : picked) {
            File[] files = dir.listFiles();
            if (files != null) for (File file : files) file.delete();
            dir.delete();
        }
        System.loadLibrary("aeri");
        super.onCreate(state);
        // As fast as the screen goes: many phones hold an app they don't know at 60 Hz.
        WindowManager.LayoutParams window = getWindow().getAttributes();
        for (Display.Mode mode : getWindowManager().getDefaultDisplay().getSupportedModes())
            window.preferredRefreshRate = Math.max(window.preferredRefreshRate, mode.getRefreshRate());
        getWindow().setAttributes(window);
        getSystemService(ConnectivityManager.class).registerDefaultNetworkCallback(new ConnectivityManager.NetworkCallback() {
            @Override public void onCapabilitiesChanged(Network network, NetworkCapabilities now) {
                PlayerService.command(5, now.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) ? 1 : 0);
            }
        });
    }

    // Asked of its surface as well: a phone that only goes by that slows down between touches.
    @Override public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {
        if (Build.VERSION.SDK_INT >= 30) holder.getSurface().setFrameRate(getWindow().getAttributes().preferredRefreshRate, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT);
        super.surfaceChanged(holder, format, width, height);
    }

    // The screen's rate as counted over 24 refreshes: what it says it has can be another.
    private volatile float counted;
    private void count() {
        Choreographer.getInstance().postFrameCallback(new Choreographer.FrameCallback() {
            long first; int seen;
            @Override public void doFrame(long at) {
                if (seen++ == 0) first = at;
                if (seen <= 24) Choreographer.getInstance().postFrameCallback(this);
                else counted = 24e9f / (at - first);
            }
        });
    }

    // Only the app's native threads call this. Blocking operations are dispatched
    // by Aeri on worker threads and the Android main looper stays responsive.
    public String aeriRequest(String op, String value) {
        switch (op) {
            case "accent":
                if (Build.VERSION.SDK_INT < 31) return "";
                return getColor(android.R.color.system_accent1_200) + "," +
                    getColor(android.R.color.system_accent1_700);
            case "background":
                runOnUiThread(() -> moveTaskToBack(true));
                return "";
            case "display":
                runOnUiThread(() -> {
                    if ("on".equals(value)) getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                    else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                });
                return "";
            case "error":
                runOnUiThread(() -> Toast.makeText(this, value, Toast.LENGTH_LONG).show());
                return "";
            case "open":
                runOnUiThread(() -> {
                    if (value.equals(getFilesDir().getPath())) { shareLogs(); return; }
                    Uri uri = Uri.parse(value);
                    Intent intent = "https".equals(uri.getScheme()) || "http".equals(uri.getScheme()) ? new Intent(Intent.ACTION_VIEW, uri)
                        : value.equals(downloads().getPath()) ? new Intent(DownloadManager.ACTION_VIEW_DOWNLOADS) : null;
                    if (intent == null) return;
                    try { startActivity(intent); }
                    catch (ActivityNotFoundException ignored) {}
                });
                return "";
            case "signout":
                runOnUiThread(() -> CookieManager.getInstance().removeAllCookies(null));
                return "";
            case "bars":
                runOnUiThread(() -> getWindow().getDecorView().setSystemUiVisibility(Integer.parseInt(value)));
                return "";
            case "share":
                runOnUiThread(() -> share(value));
                return "";
            case "hz":
                runOnUiThread(this::count);
                return getWindowManager().getDefaultDisplay().getRefreshRate() + " " + Math.round(counted);
            case "media":
                runOnUiThread(() -> PlayerService.update(this, value));
                return "";
            case "clipboard_set":
                runOnUiThread(() -> {
                    ClipboardManager cm = getSystemService(ClipboardManager.class);
                    if (cm != null) cm.setPrimaryClip(ClipData.newPlainText("Ferro", value));
                });
                return "";
            case "clipboard_get": {
                ArrayBlockingQueue<String> clip = new ArrayBlockingQueue<>(1);
                runOnUiThread(() -> {
                    String text = "";
                    try {
                        ClipboardManager cm = getSystemService(ClipboardManager.class);
                        if (cm != null && cm.hasPrimaryClip()) {
                            ClipData data = cm.getPrimaryClip();
                            if (data != null && data.getItemCount() > 0) {
                                CharSequence cs = data.getItemAt(0).coerceToText(this);
                                if (cs != null) text = cs.toString();
                            }
                        }
                    } catch (RuntimeException ignored) {}
                    clip.offer(text);
                });
                try { return clip.take(); }
                catch (InterruptedException e) { Thread.currentThread().interrupt(); return ""; }
            }
            case "text_input":
                runOnUiThread(() -> handleTextInput(value));
                return "";
        }
        synchronized (serial) {
            ArrayBlockingQueue<String> queue = new ArrayBlockingQueue<>(1);
            pending = queue;
            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed()) { queue.offer(""); return; }
                try {
                    if (op.equals("youtube") || op.equals("spotify") || op.equals("lyrics"))
                        webDialog(op, queue);
                    else files(op, new JSONObject(value), queue);
                } catch (Exception e) {
                    queue.offer("");
                    Toast.makeText(this, e.toString(), Toast.LENGTH_LONG).show();
                }
            });
            try { return queue.take(); }
            catch (InterruptedException e) { Thread.currentThread().interrupt(); return ""; }
            finally { pending = null; }
        }
    }

    // Settings > About > Log files. No other app sees the folder, so their ends go out as text.
    private void shareLogs() {
        StringBuilder text = new StringBuilder();
        for (String name : new String[]{"ferro.prev.log", "ferro.log"}) {
            try {
                byte[] log = java.nio.file.Files.readAllBytes(new File(getFilesDir(), name).toPath());
                int from = Math.max(0, log.length - 30000);
                text.append("== ").append(name).append('\n').append(new String(log, from, log.length - from)).append('\n');
            } catch (IOException ignored) {}
        }
        share(text.toString());
    }

    private void share(String text) {
        startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, text), null));
    }

    private static File downloads() { return Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS); }

    // Android has a file that Ferro didn't write since it was installed left alone.
    private static File free(File dir, String name) {
        File file = new File(dir, name);
        int dot = name.lastIndexOf('.');
        for (int i = 1; file.exists() && !file.canWrite(); i++)
            file = new File(dir, name.substring(0, dot) + " (" + i + ")" + name.substring(dot));
        return file;
    }

    private void files(String op, JSONObject args, ArrayBlockingQueue<String> queue) throws Exception {
        if (op.equals("save") || op.equals("folder")) {
            boolean save = op.equals("save");
            // From Android 11 no other app sees Ferro's own folder, and any may add to Download.
            File dir = save && Build.VERSION.SDK_INT >= 30 ? downloads()
                : getExternalFilesDir(save ? Environment.DIRECTORY_DOCUMENTS : Environment.DIRECTORY_MUSIC);
            if (dir == null) { queue.offer(""); return; }
            File target = save ? free(dir, new File(args.getString("name")).getName()) : dir;
            new AlertDialog.Builder(this).setTitle(args.getString("title")).setMessage(target.getPath())
                .setPositiveButton(android.R.string.ok, (d, w) -> queue.offer(new JSONArray().put(target.getPath()).toString()))
                .setNegativeButton(android.R.string.cancel, (d, w) -> queue.offer(""))
                .setOnCancelListener(d -> queue.offer("")).show();
            return;
        }
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType(op.equals("files") ? "audio/*" : args.getJSONArray("extensions").toString().contains("png") ? "image/*" : "*/*");
        intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, op.equals("files"));
        startActivityForResult(intent, 42);
    }

    @Override protected void onActivityResult(int request, int code, Intent intent) {
        super.onActivityResult(request, code, intent);
        ArrayBlockingQueue<String> queue = pending;
        if (request != 42 || queue == null) return;
        if (code != RESULT_OK || intent == null) { queue.offer(""); return; }
        copies.execute(() -> {
            JSONArray paths = new JSONArray();
            ClipData items = intent.getClipData();
            try {
                for (int i = 0; i < (items == null ? 1 : items.getItemCount()); i++) {
                    Uri uri = items == null ? intent.getData() : items.getItemAt(i).getUri();
                    if (uri == null || !"content".equals(uri.getScheme())) continue;
                    ContentResolver resolver = getContentResolver();
                    try (Cursor cursor = resolver.query(uri, new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null)) {
                        if (cursor == null || !cursor.moveToFirst()) continue;
                        String name = new File(cursor.getString(0)).getName();
                        if (name.isEmpty() || name.equals(".") || name.equals("..")) continue;
                        File dir = new File(getCacheDir(), java.util.UUID.randomUUID().toString());
                        if (!dir.mkdir()) continue;
                        File file = new File(dir, name);
                        try (InputStream in = resolver.openInputStream(uri); OutputStream out = new FileOutputStream(file)) {
                            byte[] buf = new byte[65536];
                            int n;
                            while ((n = in.read(buf)) != -1) out.write(buf, 0, n);
                        }
                        paths.put(file.getPath());
                    }
                }
            } catch (Exception e) { aeriRequest("error", e.toString()); }
            finally { queue.offer(paths.toString()); }
        });
    }

    private void webDialog(String op, ArrayBlockingQueue<String> queue) {
        boolean google = op.equals("youtube"), lyrics = op.equals("lyrics");
        String home = google ? "https://music.youtube.com/" : "https://open.spotify.com/";
        String challenge = "https://lyrics.api.dacubeking.com/challenge";
        Dialog dialog = new Dialog(this, android.R.style.Theme_Material_NoActionBar);
        browser = dialog;
        WebView view = new WebView(this);
        view.getSettings().setJavaScriptEnabled(true);
        view.getSettings().setDomStorageEnabled(true);
        view.getSettings().setAllowFileAccess(false);
        view.getSettings().setAllowContentAccess(false);
        view.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest req) {
                return !"https".equals(req.getUrl().getScheme());
            }
            @Override public void onPageFinished(WebView v, String url) {
                if (lyrics && challenge.equals(url)) {
                    v.evaluateJavascript("window.addEventListener('message',e=>{if(e.origin===location.origin && e.data && e.data.type==='turnstile-token')window.aeriToken=e.data.token})", null);
                    v.postDelayed(new Runnable() {
                        public void run() {
                            if (!dialog.isShowing() || !challenge.equals(v.getUrl())) return;
                            v.evaluateJavascript("window.aeriToken || null", value -> {
                                if (value == null || value.equals("null")) { v.postDelayed(this, 500); return; }
                                try { queue.offer(new JSONArray("[" + value + "]").getString(0)); }
                                catch (JSONException ignored) {}
                                dialog.dismiss();
                            });
                        }
                    }, 500);
                } else if (!lyrics && url.startsWith(home)) {
                    String cookies = CookieManager.getInstance().getCookie(home);
                    if (cookies == null) return;
                    for (String part : cookies.split(";")) {
                        if (part.trim().startsWith(google ? "SAPISID=" : "sp_dc=")) {
                            queue.offer(google ? cookies : part.trim().substring(6));
                            dialog.dismiss();
                            return;
                        }
                    }
                }
            }
        });
        dialog.setContentView(view);
        dialog.setOnDismissListener(d -> { queue.offer(""); view.destroy(); browser = null; });
        dialog.show();
        view.loadUrl(lyrics ? challenge : google ?
            "https://accounts.google.com/ServiceLogin?service=youtube&continue=https%3A%2F%2Fmusic.youtube.com%2F" :
            "https://accounts.spotify.com/en/login?continue=https%3A%2F%2Fopen.spotify.com%2F");
    }

    private void hideNativeInput(boolean notifyRust) {
        if (kbListener != null) {
            getWindow().getDecorView().getViewTreeObserver().removeOnGlobalLayoutListener(kbListener);
            kbListener = null;
        }
        kbWasVisible = false;
        if (inputDialog != null && inputDialog.isShowing()) {
            Dialog d = inputDialog;
            inputDialog = null;
            if (!notifyRust) nativeSubmitted = true;
            d.dismiss();
        }
    }

    private void handleTextInput(String raw) {
        try {
            JSONObject cfg = new JSONObject(raw);
            if (!cfg.optBoolean("show", false)) {
                hideNativeInput(false);
                return;
            }
            hideNativeInput(false);
            nativeSubmitted = false;

            float density = getResources().getDisplayMetrics().density;
            // Put the box exactly over the text field that Rust drew (values are in pixels).
            int width = cfg.getInt("w");
            int height = cfg.getInt("h");
            int left = cfg.getInt("x");
            // A field low on the page moves up only as far as needed to stay above the keyboard.
            int maxTop = Math.round(getResources().getDisplayMetrics().heightPixels * 0.45f) - height;
            int top = cfg.getInt("y");
            // A field the keyboard would cover gets its box docked under the status bar,
            // rather than left floating over other fields.
            if (top > maxTop) {
                WindowInsets insets = getWindow().getDecorView().getRootWindowInsets();
                top = (insets == null ? 0 : insets.getSystemWindowInsetTop()) + Math.round(8 * density);
                left = Math.round(12 * density);
                width = getResources().getDisplayMetrics().widthPixels - 2 * left;
            }
            boolean password = cfg.optBoolean("password", false);
            boolean multiline = cfg.optBoolean("multiline", false);

            EditText edit = new EditText(this);
            edit.setSingleLine(!multiline);
            if (multiline) edit.setInputType(android.text.InputType.TYPE_CLASS_TEXT | android.text.InputType.TYPE_TEXT_FLAG_MULTI_LINE);
            else if (password) edit.setInputType(android.text.InputType.TYPE_CLASS_TEXT | android.text.InputType.TYPE_TEXT_VARIATION_PASSWORD);
            edit.setImeOptions((multiline ? EditorInfo.IME_ACTION_NONE : EditorInfo.IME_ACTION_SEARCH) | EditorInfo.IME_FLAG_NO_EXTRACT_UI);
            edit.setTextColor(Color.WHITE);
            edit.setHintTextColor(Color.argb(160, 255, 255, 255));
            edit.setTextSize(15f);
            edit.setGravity(Gravity.CENTER_VERTICAL);
            edit.setHorizontallyScrolling(!multiline);
            edit.setLongClickable(true);
            edit.setCursorVisible(true);
            GradientDrawable bg = new GradientDrawable();
            bg.setColor(Color.argb(255, 32, 32, 38));
            bg.setCornerRadius(multiline ? 14 * density : height / 2f);
            bg.setStroke(Math.max(1, Math.round(density)), Color.argb(85, 255, 255, 255));
            edit.setBackground(bg);
            int padH = Math.round(18f * density);
            edit.setPadding(padH, 0, padH, 0);
            edit.setHint(cfg.optString("hint", ""));
            String initial = cfg.optString("text", "");
            nativeUpdating = true;
            edit.setText(initial);
            edit.setSelection(initial.length());
            nativeUpdating = false;

            edit.addTextChangedListener(new TextWatcher() {
                @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) {}
                @Override public void onTextChanged(CharSequence s, int start, int before, int count) {}
                @Override public void afterTextChanged(Editable s) {
                    if (!nativeUpdating) nativeTextInput(0, s == null ? "" : s.toString());
                }
            });

            Dialog dialog = new Dialog(this, android.R.style.Theme_Material_NoActionBar);
            dialog.setContentView(edit);
            dialog.setCanceledOnTouchOutside(true);
            dialog.setOnDismissListener(d -> {
                if (kbListener != null) {
                    getWindow().getDecorView().getViewTreeObserver().removeOnGlobalLayoutListener(kbListener);
                    kbListener = null;
                }
                kbWasVisible = false;
                String text = edit.getText() == null ? "" : edit.getText().toString();
                if (inputDialog == d) inputDialog = null;
                nativeInput = null;
                if (!nativeSubmitted) nativeTextInput(2, text);
            });

            edit.setOnEditorActionListener((v, actionId, ev) -> {
                if (multiline) return false;
                if (actionId == EditorInfo.IME_ACTION_SEARCH
                    || actionId == EditorInfo.IME_ACTION_DONE
                    || actionId == EditorInfo.IME_ACTION_GO
                    || (ev != null && ev.getKeyCode() == KeyEvent.KEYCODE_ENTER && ev.getAction() == KeyEvent.ACTION_DOWN)) {
                    String text = edit.getText() == null ? "" : edit.getText().toString();
                    nativeSubmitted = true;
                    nativeTextInput(1, text);
                    dialog.dismiss();
                    return true;
                }
                return false;
            });

            Window win = dialog.getWindow();
            if (win != null) {
                win.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(Color.TRANSPARENT));
                win.setGravity(Gravity.TOP | Gravity.LEFT);
                win.getDecorView().setPadding(0, 0, 0, 0);
                win.setDimAmount(0f);
                WindowManager.LayoutParams lp = win.getAttributes();
                lp.x = left;
                lp.y = top;
                lp.width = width;
                lp.height = height;
                lp.flags |= WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL
                    | WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN
                    | WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS;
                win.setAttributes(lp);
                win.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE
                    | WindowManager.LayoutParams.SOFT_INPUT_ADJUST_NOTHING);
            }

            View root = getWindow().getDecorView();
            kbWasVisible = false;
            kbListener = () -> {
                Rect r = new Rect();
                root.getWindowVisibleDisplayFrame(r);
                int screenH = root.getRootView().getHeight();
                if (screenH <= 0) return;
                boolean visible = (screenH - r.bottom) > screenH * 0.15;
                if (visible) {
                    kbWasVisible = true;
                } else if (kbWasVisible) {
                    hideNativeInput(true);
                }
            };
            root.getViewTreeObserver().addOnGlobalLayoutListener(kbListener);

            nativeInput = edit;
            inputDialog = dialog;
            dialog.show();
            edit.requestFocus();
        } catch (JSONException | RuntimeException e) {
            android.util.Log.w("text_input", "Native input dialog error", e);
        }
    }

    @Override protected void onDestroy() {
        if (inputDialog != null) inputDialog.dismiss();
        if (browser != null) browser.dismiss();
        if (pending != null) pending.offer("");
        copies.shutdownNow();
        stopService(new Intent(this, PlayerService.class));
        super.onDestroy();
    }
}
