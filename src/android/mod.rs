//! Android host for the same egui App and playback threads used on desktop.
use jni::{JavaVM, objects::{JObject, JString, JValue}};
use std::path::PathBuf;

pub mod rfd;
pub mod tray;

pub static ACTIVITY: std::sync::Mutex<Option<android_activity::AndroidApp>> = std::sync::Mutex::new(None);

// The activity is the global JNI reference owned by android-activity. Keep all
// argument/result locals in a frame since the egui thread lives for the whole run.
fn request(action: &str, value: &str) -> anyhow::Result<String> {
    let app = ACTIVITY.lock().unwrap().clone().ok_or_else(|| anyhow::anyhow!("Activity closed"))?;
    let context = ndk_context::android_context();
    // SAFETY: android-activity installs these handles before calling android_main.
    let vm = unsafe { JavaVM::from_raw(context.vm().cast()) }?;
    let mut env = vm.attach_current_thread()?;
    env.with_local_frame(12, |env| {
        let activity = unsafe { JObject::from_raw(app.activity_as_ptr().cast()) };
        let op = env.new_string(action)?;
        let arg = env.new_string(value)?;
        let result = env.call_method(&activity, "aeriRequest",
            "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;",
            &[JValue::Object(&op), JValue::Object(&arg)])?.l()?;
        let text = JString::from(result);
        Ok(env.get_string(&text)?.into())
    })
}

pub fn accent() -> Option<[egui::Color32; 2]> {
    let colors = request("accent", "").ok()?;
    let (dark, light) = colors.split_once(',')?;
    let rgb = |s: &str| {
        let [_, r, g, b] = s.parse::<i32>().ok()?.to_be_bytes();
        Some(egui::Color32::from_rgb(r, g, b))
    };
    Some([rgb(dark)?, rgb(light)?])
}

pub fn message(action: &str, value: &str) {
    if let Err(e) = request(action, value) { log::warn!("Android {action}: {e}"); }
}

pub fn clipboard_set(text: &str) {
    message("clipboard_set", text);
}

pub fn clipboard_get() -> Option<String> {
    request("clipboard_get", "").ok().filter(|s| !s.is_empty())
}

#[derive(Default)]
struct NativeInputState {
    field: Option<egui::Id>,
    rect: Option<egui::Rect>,
    seen: bool,
    text: Option<String>,
    submitted: bool,
    closed: bool,
    /// The egui text box under Android's, and where Android's was last put (pixels).
    under: Option<egui::Rect>,
    at: [i32; 4],
    lifted: bool,
}

static NATIVE_INPUT: std::sync::Mutex<NativeInputState> = std::sync::Mutex::new(NativeInputState {
    field: None,
    rect: None,
    seen: false,
    text: None,
    submitted: false,
    closed: false,
    under: None,
    at: [0; 4],
    lifted: false,
});

pub fn open_native_input(field: egui::Id, rect: egui::Rect, ppp: f32, text: &str, hint: &str) {
    open_native_input_with(field, rect, ppp, text, hint, false, false);
}

/// Whether the native box is open for `field`.
pub fn native_input_open(field: egui::Id) -> bool {
    NATIVE_INPUT.lock().is_ok_and(|st| st.field == Some(field))
}

pub fn open_native_input_with(field: egui::Id, rect: egui::Rect, ppp: f32, text: &str, hint: &str, password: bool, multiline: bool) {
    if let Ok(mut st) = NATIVE_INPUT.lock() {
        *st = NativeInputState {
            field: Some(field),
            rect: Some(rect),
            seen: true,
            text: None,
            submitted: false,
            closed: false,
            ..Default::default()
        };
    }
    let payload = serde_json::json!({
        "show": true,
        "x": (rect.left() * ppp).round() as i32,
        "y": (rect.top() * ppp).round() as i32,
        "w": (rect.width() * ppp).round() as i32,
        "h": (rect.height() * ppp).round() as i32,
        "text": text,
        "hint": hint,
        "password": password,
        "multiline": multiline,
    })
    .to_string();
    message("text_input", &payload);
}

pub fn close_native_input() {
    let was_open = NATIVE_INPUT.lock().ok().is_some_and(|mut st| {
        let open = st.field.take().is_some();
        st.rect = None;
        st.seen = false;
        st.text = None;
        st.submitted = false;
        st.closed = false;
        st.under = None;
        open
    });
    if was_open {
        message("text_input", r#"{"show":false}"#);
    }
}

pub fn end_native_input_frame() {
    let close = NATIVE_INPUT.lock().ok().is_some_and(|mut st| {
        if st.field.is_none() {
            return false;
        }
        if !st.seen {
            return true;
        }
        st.seen = false;
        false
    });
    if close {
        close_native_input();
    }
}

/// Android's box has no background: it stays right over `resp` as the page moves.
pub fn poll_native_input(resp: &egui::Response, _rect: egui::Rect) -> (Option<String>, bool, bool) {
    let field = resp.id;
    let ctx = &resp.ctx;
    let ppp = ctx.pixels_per_point();
    let px = |v: f32| (v * ppp).round() as i32;
    let rect = resp.rect.expand2(egui::vec2(0.0, 4.0));
    // Scrolled out of sight: off the screen, with the keyboard kept.
    let hidden = resp.interact_rect.height() < resp.rect.height() * 0.6;
    let at = [px(rect.left()), if hidden { -10_000 } else { px(rect.top()) }, px(rect.width()), px(rect.height())];
    let Ok(mut st) = NATIVE_INPUT.lock() else { return (None, false, false) };
    if st.field != Some(field) {
        return (None, false, false);
    }
    st.seen = true;
    st.under = Some(resp.rect);
    let moved = st.at != at;
    st.at = at;
    // Once: a box the keyboard would cover has its page scrolled up.
    if !st.lifted && resp.rect.bottom() > ctx.content_rect().height() * 0.45 {
        resp.scroll_to_me(Some(egui::Align::Center));
    }
    st.lifted = true;
    let text = st.text.take();
    let submitted = std::mem::take(&mut st.submitted);
    let closed = std::mem::take(&mut st.closed);
    if submitted || closed {
        st.field = None;
        st.rect = None;
        st.seen = false;
        st.under = None;
    }
    // Not under the lock: Java's replies take it too.
    drop(st);
    if moved && !submitted && !closed {
        message("text_input", &serde_json::json!({"move": true, "x": at[0], "y": at[1], "w": at[2], "h": at[3]}).to_string());
    }
    (text, submitted, closed)
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_app_aerimusic_android_AeriActivity_nativeTextInput(
    mut env: jni::JNIEnv,
    _: jni::objects::JClass,
    event: i32,
    text: jni::objects::JString,
) {
    let Ok(value) = env.get_string(&text).map(String::from) else { return };
    if let Ok(mut st) = NATIVE_INPUT.lock() {
        st.text = Some(value);
        match event {
            1 => st.submitted = true,
            2 => st.closed = true,
            _ => {}
        }
    }
}

/// A text box that asks for its focus again, as each tap on it does, has egui close the keyboard
/// and open it, to end what's being composed. Android may leave it closed, and nothing is
/// composed here: only open it.
pub struct Keyboard;

impl egui::Plugin for Keyboard {
    fn debug_name(&self) -> &'static str { "keyboard" }

    fn output_hook(&mut self, _: &egui::Context, out: &mut egui::FullOutput) {
        // Android draws the text being typed: egui's copy of it is left out.
        if let Some(under) = NATIVE_INPUT.lock().ok().and_then(|st| st.under) {
            fn blank(shape: &mut egui::Shape, under: egui::Rect) {
                match shape {
                    egui::Shape::Vec(shapes) => shapes.iter_mut().for_each(|s| blank(s, under)),
                    egui::Shape::Text(t) if under.expand(2.0).contains(t.visual_bounding_rect().center()) => *shape = egui::Shape::Noop,
                    _ => {}
                }
            }
            out.shapes.iter_mut().for_each(|c| blank(&mut c.shape, under));
        }
        for cmd in &out.platform_output.commands {
            if let egui::OutputCommand::CopyText(text) = cmd {
                clipboard_set(text);
            }
        }
        if out.platform_output.ime.as_mut().is_some_and(|i| std::mem::take(&mut i.should_interrupt_composition))
            && let Some(root) = out.viewport_output.get_mut(&egui::ViewportId::ROOT)
        {
            root.commands.push(egui::ViewportCommand::IMEAllowed(true));
        }
    }
}

/// The window, with what's under the status bar and, in the phone layout, the navigation bar.
/// Both stay in sight over the app's background, and `phone::BARS` is how much they take.
pub fn behind_bars(window: egui::Rect) -> egui::Rect {
    let Some(app) = ACTIVITY.lock().unwrap().clone() else { return window };
    let inside = app.content_rect();
    let Some(px) = app.native_window().filter(|_| inside.bottom > inside.top) else { return window };
    let points = |x: i32, y: i32| egui::pos2(x as f32, y as f32) * (window.width() / px.width() as f32);
    let clear = egui::Rect::from_min_max(points(inside.left, inside.top), points(inside.right, inside.bottom)).intersect(window);
    let bottom = if clear.width() < crate::phone::NARROW { window.bottom() } else { clear.bottom() };
    for (bar, height) in crate::phone::BARS.iter().zip([clear.top() - window.top(), bottom - clear.bottom()]) {
        bar.store(height.to_bits(), std::sync::atomic::Ordering::Relaxed);
    }
    clear.with_min_y(window.top()).with_max_y(bottom)
}

/// What's on the status and navigation bars, dark where the app is light under them:
/// `SYSTEM_UI_FLAG_LIGHT_STATUS_BAR` and `SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR`.
pub fn bars(ctx: &egui::Context, light: bool) {
    let flags = if light { 0x2000 | if crate::phone::bottom() > 0.0 { 0x10 } else { 0 } } else { 0 };
    let was = ctx.data_mut(|d| std::mem::replace(d.get_temp_mut_or(egui::Id::unique("bars"), 0), flags));
    if was != flags { message("bars", &flags.to_string()); }
}

/// How it runs here, for the log: after every 3 seconds of dragging, and of what moves by
/// itself, the frames a second, where their time went, and how many took one, two or more
/// refreshes of the screen. Then what the screen's rate came to when counted, and how busy the
/// graphics chip is and at what speed, where a phone tells (Qualcomm's).
/// `moves`: whether something does, and a finger moves it. `drew`: the last frame's time
/// without the wait for the screen.
pub fn note_frame(moves: Option<bool>, drew: f32) {
    #[derive(Clone, Copy)]
    struct Seen { frames: f64, ms: f64, cpu: f64, drew: f64, most: f64, took: [u32; 3] }
    const NONE: Seen = Seen { frames: 0.0, ms: 0.0, cpu: 0.0, drew: 0.0, most: 0.0, took: [0; 3] };
    static STATE: std::sync::Mutex<(f64, f64, f64, [Seen; 2])> = std::sync::Mutex::new((0.0, 0.0, 0.0, [NONE; 2]));
    let clock = |id| {
        let mut t = libc::timespec { tv_sec: 0, tv_nsec: 0 };
        // SAFETY: it only writes the time.
        unsafe { libc::clock_gettime(id, &mut t) };
        t.tv_sec as f64 * 1e3 + t.tv_nsec as f64 / 1e6
    };
    let (now, cpu) = (clock(libc::CLOCK_MONOTONIC), clock(libc::CLOCK_THREAD_CPUTIME_ID));
    let mut state = STATE.lock().unwrap();
    if state.0 == 0.0 {
        // SAFETY: only this thread, the one that draws: ahead of downloads and decoding.
        unsafe { libc::setpriority(libc::PRIO_PROCESS, 0, -8) };
    }
    let ask = || request("hz", "").ok().and_then(|a| a.split_once(' ').map(|(hz, counted)| (hz.parse().unwrap_or(60.0), counted.to_owned()))).unwrap_or((60.0, String::new()));
    if state.2 == 0.0 {
        state.2 = ask().0;
    }
    let (gap, worked, hz) = (now - state.0, cpu - state.1, state.2);
    (state.0, state.1) = (now, cpu);
    // Further apart, nothing moved.
    let Some(finger) = moves.filter(|_| gap <= 90.0) else { return };
    let s = &mut state.3[usize::from(finger)];
    (s.frames, s.ms, s.cpu, s.drew, s.most) = (s.frames + 1.0, s.ms + gap, s.cpu + worked, s.drew + f64::from(drew) * 1e3, s.most.max(worked));
    s.took[((gap * hz / 1e3).round() as usize).clamp(1, 3) - 1] += 1;
    if s.ms > 3000.0 {
        let Seen { frames: n, ms, cpu, drew, most, took } = std::mem::replace(s, NONE);
        // Asked again: the phone changes it.
        let (next, counted) = ask();
        let gpu = ["gpu_busy_percentage", "gpuclk"].map(|f| std::fs::read_to_string(format!("/sys/class/kgsl/kgsl-3d0/{f}")).unwrap_or_default().trim().to_owned());
        log::info!("{}: {:.0} frames a second of {hz:.0} (counted {counted}), {:.1} ms of processor ({most:.0} at most), {:.1} drawing, {:.1} waiting; refreshes {took:?}; graphics {gpu:?}", if finger { "finger" } else { "by itself" }, n * 1e3 / ms, cpu / n, drew / n, (ms - drew) / n);
        state.2 = next;
    }
}

/// Lists let go of coast as far as Android's own (`OverScroller`): a slow flick much less than
/// egui's, whose half a second at any speed is iOS's.
pub fn fling(ctx: &egui::Context) {
    let speed = ctx.input(|i| i.pointer.velocity().length());
    let decay = (0.1616 * (speed / 778.35).powf(0.7363)).clamp(0.12, 0.45);
    ctx.all_styles_mut(|s| s.spacing.scroll.kinetic.decay_time = decay);
}

mod layout;
pub use layout::{Layout, slider_touch};

pub mod login {
    use super::*;
    #[derive(Clone, Copy)]
    pub enum Site { Google, Spotify }
    pub enum Outcome { Cookie(String), Cancelled, Failed(String) }
    pub fn spawn(site: Site, _: PathBuf, done: impl FnOnce(Outcome) + Send + 'static) {
        std::thread::spawn(move || {
            let action = match site { Site::Google => "youtube", Site::Spotify => "spotify" };
            done(match request(action, "") {
                Ok(s) if s.is_empty() => Outcome::Cancelled,
                Ok(s) => Outcome::Cookie(s),
                Err(e) => Outcome::Failed(e.to_string()),
            });
        });
    }
    pub fn forget(_: &std::path::Path) { message("signout", ""); }
}

pub mod turnstile {
    pub fn obtain(_: std::path::PathBuf) -> anyhow::Result<String> {
        let token = super::request("lyrics", "")?;
        anyhow::ensure!(!token.is_empty(), "Lyrics verification canceled");
        Ok(token)
    }
}

static MOBILE_DATA: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

pub fn on_mobile_data() -> bool {
    MOBILE_DATA.load(std::sync::atomic::Ordering::Relaxed)
}

use souvlaki::{MediaControlEvent, MediaPosition};
type Handler = Box<dyn Fn(MediaControlEvent) + Send + Sync>;
static CONTROLS: std::sync::Mutex<Option<Handler>> = std::sync::Mutex::new(None);

pub fn controls(handler: Option<Handler>) {
    *CONTROLS.lock().unwrap() = handler;
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_app_aerimusic_android_PlayerService_command(
    _: jni::JNIEnv, _: jni::objects::JClass, action: i32, pos: i64,
) {
    let ev = match action {
        0 => MediaControlEvent::Pause,
        1 => MediaControlEvent::Play,
        2 => MediaControlEvent::Next,
        3 => MediaControlEvent::Previous,
        4 => MediaControlEvent::SetPosition(MediaPosition(std::time::Duration::from_millis(pos.max(0) as u64))),
        5 => return MOBILE_DATA.store(pos == 1, std::sync::atomic::Ordering::Relaxed),
        6 => {
            let duck = pos == 1;
            if crate::audio::DUCKED.swap(duck, std::sync::atomic::Ordering::Relaxed) != duck {
                log::info!("another app's sound: {}", if duck { "quieter under it" } else { "over" });
            }
            return;
        }
        _ => return,
    };
    if let Ok(guard) = CONTROLS.lock() && let Some(send) = &*guard { send(ev); }
}
