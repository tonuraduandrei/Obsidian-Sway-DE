#!/usr/bin/env python3
import os
import sys
import time
import math
import subprocess
import urllib.request
import hashlib
import cairo
import gi

gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GdkPixbuf, GLib, GtkLayerShell

PID_FILE = "/tmp/obsidian-media-popup.pid"
CACHE_DIR = "/tmp/obsidian-media-art"
CSS_PATH = os.path.expanduser("~/.config/sway/scripts/media-popup.css")

CARD_W = 350


def toggle_existing():
    if os.path.exists(PID_FILE):
        try:
            with open(PID_FILE, "r") as f:
                old_pid = int(f.read().strip())
            os.kill(old_pid, 15)
            os.remove(PID_FILE)
            sys.exit(0)
        except (ProcessLookupError, ValueError, FileNotFoundError):
            pass
    with open(PID_FILE, "w") as f:
        f.write(str(os.getpid()))


def run_playerctl(*args):
    try:
        out = subprocess.check_output(
            ["playerctl", *args], stderr=subprocess.DEVNULL
        )
        return out.decode("utf-8").strip()
    except subprocess.CalledProcessError:
        return ""


def format_time(seconds):
    seconds = max(0, int(seconds))
    mins, secs = divmod(seconds, 60)
    return f"{mins}:{secs:02d}"


def round_pixbuf(pixbuf, w, h, radius):
    scaled = pixbuf.scale_simple(w, h, GdkPixbuf.InterpType.BILINEAR)
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    ctx = cairo.Context(surface)

    ctx.new_sub_path()
    ctx.arc(w - radius, radius, radius, -math.pi / 2, 0)
    ctx.arc(w - radius, h - radius, radius, 0, math.pi / 2)
    ctx.arc(radius, h - radius, radius, math.pi / 2, math.pi)
    ctx.arc(radius, radius, radius, math.pi, 3 * math.pi / 2)
    ctx.close_path()
    ctx.clip()

    Gdk.cairo_set_source_pixbuf(ctx, scaled, 0, 0)
    ctx.paint()
    return Gdk.pixbuf_get_from_surface(surface, 0, 0, w, h)


def make_cropped_blurred_bg(raw, w, h, radius):
    rw, rh = raw.get_width(), raw.get_height()
    target_ratio = w / max(1, h)
    src_ratio = rw / max(1, rh)

    if src_ratio < target_ratio:
        crop_w = rw
        crop_h = max(1, int(rw / target_ratio))
    else:
        crop_h = rh
        crop_w = max(1, int(rh * target_ratio))

    x = (rw - crop_w) // 2
    y = (rh - crop_h) // 2
    cropped = raw.new_subpixbuf(x, y, crop_w, crop_h)
    tiny = cropped.scale_simple(16, 6, GdkPixbuf.InterpType.BILINEAR)
    return round_pixbuf(tiny, w, h, radius)


class MediaPopup(Gtk.Window):
    def __init__(self):
        super().__init__(type=Gtk.WindowType.TOPLEVEL)
        self.last_art_url = None
        self.last_bg_h = 0
        self.raw_pixbuf = None
        self.opened_at = time.monotonic()
        self.is_seeking = False
        self.track_length = 0.0

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.TOP, True)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.LEFT, True)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.TOP, 8)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.LEFT, 165)
        GtkLayerShell.set_keyboard_mode(
            self, GtkLayerShell.KeyboardMode.ON_DEMAND
        )

        self.set_decorated(False)
        self.set_resizable(False)
        self.set_app_paintable(True)
        visual = self.get_screen().get_rgba_visual()
        if visual:
            self.set_visual(visual)

        provider = Gtk.CssProvider()
        if os.path.exists(CSS_PATH):
            provider.load_from_path(CSS_PATH)
            Gtk.StyleContext.add_provider_for_screen(
                Gdk.Screen.get_default(),
                provider,
                Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION,
            )

        overlay = Gtk.Overlay()
        self.add(overlay)

        # Background image (dynamically resized to match fg_box height)
        self.bg_image = Gtk.Image()
        self.bg_image.set_halign(Gtk.Align.START)
        self.bg_image.set_valign(Gtk.Align.START)
        overlay.add(self.bg_image)

        # Foreground box drives the true dynamic height of the card
        self.fg_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.fg_box.set_size_request(CARD_W, -1)
        self.fg_box.get_style_context().add_class("card-overlay")
        self.fg_box.connect("size-allocate", self.on_fg_resize)
        overlay.add_overlay(self.fg_box)

        top_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=14)
        self.fg_box.pack_start(top_row, True, True, 0)

        self.art_image = Gtk.Image()
        self.art_image.set_size_request(64, 64)
        self.art_image.set_valign(Gtk.Align.CENTER)
        top_row.pack_start(self.art_image, False, False, 0)

        right_col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        right_col.set_valign(Gtk.Align.CENTER)
        top_row.pack_start(right_col, True, True, 0)

        self.title_label = Gtk.Label(label="No Media Playing")
        self.title_label.set_xalign(0)
        self.title_label.set_line_wrap(True)
        self.title_label.set_line_wrap_mode(2)
        self.title_label.set_max_width_chars(27)
        self.title_label.get_style_context().add_class("track-title")
        right_col.pack_start(self.title_label, False, False, 0)

        self.subtitle_label = Gtk.Label(label="")
        self.subtitle_label.set_xalign(0)
        self.subtitle_label.set_ellipsize(3)
        self.subtitle_label.set_max_width_chars(28)
        self.subtitle_label.get_style_context().add_class("track-subtitle")
        right_col.pack_start(self.subtitle_label, False, False, 0)

        controls = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        controls.set_halign(Gtk.Align.START)
        controls.set_margin_start(16)
        controls.get_style_context().add_class("transport-box")
        right_col.pack_start(controls, False, False, 0)

        prev_btn = Gtk.Button(label="⏮")
        prev_btn.get_style_context().add_class("transport-btn")
        prev_btn.connect("clicked", lambda _: self.control("previous"))

        self.play_btn = Gtk.Button(label="⏸")
        self.play_btn.get_style_context().add_class("transport-btn")
        self.play_btn.connect("clicked", lambda _: self.control("play-pause"))

        next_btn = Gtk.Button(label="⏭")
        next_btn.get_style_context().add_class("transport-btn")
        next_btn.connect("clicked", lambda _: self.control("next"))

        controls.pack_start(prev_btn, False, False, 0)
        controls.pack_start(self.play_btn, False, False, 0)
        controls.pack_start(next_btn, False, False, 0)

        progress_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        progress_row.get_style_context().add_class("progress-box")
        self.fg_box.pack_start(progress_row, False, False, 0)

        self.elapsed_label = Gtk.Label(label="0:00")
        self.elapsed_label.get_style_context().add_class("time-label")
        progress_row.pack_start(self.elapsed_label, False, False, 0)

        self.scale = Gtk.Scale.new_with_range(
            Gtk.Orientation.HORIZONTAL, 0, 100, 1
        )
        self.scale.set_draw_value(False)
        self.scale.get_style_context().add_class("progress-scale")
        self.scale.connect("button-press-event", self.on_seek_start)
        self.scale.connect("button-release-event", self.on_seek_end)
        self.scale.connect("value-changed", self.on_seek_move)
        progress_row.pack_start(self.scale, True, True, 0)

        self.total_label = Gtk.Label(label="0:00")
        self.total_label.get_style_context().add_class("time-label")
        progress_row.pack_start(self.total_label, False, False, 0)

        self.connect("key-press-event", self.on_key_press)
        self.connect("focus-out-event", self.on_focus_out)
        self.connect("destroy", lambda *_: self.cleanup_and_quit())

        self.refresh_metadata()
        GLib.timeout_add(1000, self.refresh_metadata)

    def on_fg_resize(self, _, alloc):
        if alloc.height > 10 and alloc.height != self.last_bg_h:
            self.last_bg_h = alloc.height
            self.resize(CARD_W, alloc.height)
            self.update_bg_pixbuf()

    def update_bg_pixbuf(self):
        if self.raw_pixbuf and self.last_bg_h > 10:
            self.bg_image.set_from_pixbuf(
                make_cropped_blurred_bg(
                    self.raw_pixbuf, CARD_W, self.last_bg_h, 14
                )
            )
        else:
            self.bg_image.clear()

    def on_key_press(self, _, event):
        if event.keyval == Gdk.KEY_Escape:
            self.cleanup_and_quit()

    def on_focus_out(self, *_):
        if time.monotonic() - self.opened_at > 0.35:
            self.cleanup_and_quit()

    def on_seek_start(self, *_):
        self.is_seeking = True
        return False

    def on_seek_move(self, scale):
        if self.is_seeking:
            self.elapsed_label.set_text(format_time(scale.get_value()))

    def on_seek_end(self, scale, *_):
        pos = scale.get_value()
        run_playerctl("position", f"{pos:.2f}")
        self.elapsed_label.set_text(format_time(pos))
        self.is_seeking = False
        return False

    def control(self, cmd):
        run_playerctl(cmd)
        GLib.timeout_add(150, self.refresh_metadata)

    def load_album_art(self, art_url):
        if art_url == self.last_art_url:
            return
        self.last_art_url = art_url
        os.makedirs(CACHE_DIR, exist_ok=True)
        local_path = None

        if art_url.startswith("file://"):
            local_path = urllib.request.unquote(art_url[7:])
        elif art_url.startswith(("http://", "https://")):
            hashed = hashlib.md5(art_url.encode()).hexdigest() + ".jpg"
            local_path = os.path.join(CACHE_DIR, hashed)
            if not os.path.exists(local_path):
                try:
                    urllib.request.urlretrieve(art_url, local_path)
                except Exception:
                    local_path = None

        if local_path and os.path.exists(local_path):
            try:
                self.raw_pixbuf = GdkPixbuf.Pixbuf.new_from_file(local_path)
                self.art_image.set_from_pixbuf(
                    round_pixbuf(self.raw_pixbuf, 64, 64, 12)
                )
                self.update_bg_pixbuf()
                return
            except Exception:
                pass

        self.raw_pixbuf = None
        self.art_image.set_from_icon_name(
            "audio-x-generic", Gtk.IconSize.DIALOG
        )
        self.bg_image.clear()

    def refresh_metadata(self):
        status = run_playerctl("status")
        if not status:
            self.title_label.set_text("No Media Playing")
            self.subtitle_label.set_text("Start playback to control")
            self.play_btn.set_label("▶")
            self.elapsed_label.set_text("0:00")
            self.total_label.set_text("0:00")
            self.scale.set_value(0)
            self.load_album_art("")
            return True

        title = run_playerctl("metadata", "title") or "Unknown Title"
        artist = run_playerctl("metadata", "artist") or "Unknown Artist"
        album = run_playerctl("metadata", "album")
        art_url = run_playerctl("metadata", "mpris:artUrl")

        self.title_label.set_text(title)
        # Keep subtitle single-line (artist or album) so long YouTube titles don't duplicate
        if album and album != title:
            sub = f"{artist} - {album}"
        else:
            sub = artist
        self.subtitle_label.set_text(sub)
        self.play_btn.set_label("⏸" if status == "Playing" else "▶")
        self.load_album_art(art_url)

        raw_len = run_playerctl("metadata", "mpris:length")
        raw_pos = run_playerctl("position")
        try:
            length_sec = float(raw_len) / 1_000_000.0 if raw_len else 0.0
            pos_sec = float(raw_pos) if raw_pos else 0.0
        except ValueError:
            length_sec, pos_sec = 0.0, 0.0

        if length_sec > 0:
            self.track_length = length_sec
            self.scale.set_range(0, length_sec)
            self.total_label.set_text(format_time(length_sec))
            if not self.is_seeking:
                self.scale.set_value(min(pos_sec, length_sec))
                self.elapsed_label.set_text(format_time(pos_sec))
        else:
            self.total_label.set_text("--:--")
            if not self.is_seeking:
                self.elapsed_label.set_text(format_time(pos_sec))

        return True

    def cleanup_and_quit(self):
        if os.path.exists(PID_FILE):
            try:
                os.remove(PID_FILE)
            except FileNotFoundError:
                pass
        Gtk.main_quit()


if __name__ == "__main__":
    toggle_existing()
    win = MediaPopup()
    win.show_all()
    Gtk.main()
