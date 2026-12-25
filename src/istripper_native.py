#!/usr/bin/env python3
"""Native Linux iStripper-style desktop player.

Official iStripper is closed-source Windows/macOS software, so a true
native port of their binary is impossible without Totem's source code.
This is a native GTK4 reimplementation of the desktop-player idea:
a frameless, always-on-top, draggable window that plays shows from
~/Videos/istripper (or files you open), with Tux in the corner.
It does not bypass iStripper accounts, credits or DRM.
"""
import os
import sys

if "--help" in sys.argv:
    print("istripper-native: natywny odtwarzacz desktopowy (GTK4).")
    print("Shows wrzuć do ~/Videos/istripper albo otwórz przyciskiem.")
    raise SystemExit(0)

import gi

gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, Gio, GLib


class Player(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="pl.cwel.istripper-native")
        self.video = None
        self.playlist = []
        self.index = 0

    def do_activate(self):
        win = Gtk.ApplicationWindow(application=self, title="iStripper native")
        win.set_default_size(360, 640)
        win.set_decorated(False)
        win.set_resizable(True)

        overlay = Gtk.Overlay()
        self.video = Gtk.Video(autoplay=True, loop=True)
        overlay.set_child(self.video)

        bar = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        bar.set_halign(Gtk.Align.CENTER)
        bar.set_valign(Gtk.Align.END)
        for label, cb in [
            ("Otwórz show", self.on_open),
            ("Następny", self.on_next),
            ("Zamknij", lambda *_: win.close()),
        ]:
            btn = Gtk.Button(label=label)
            btn.connect("clicked", cb)
            bar.append(btn)
        overlay.add_overlay(bar)

        tux_path = os.environ.get("ISTRIPPER_TUX", "")
        if tux_path and os.path.exists(tux_path):
            tux = Gtk.Picture.new_for_filename(tux_path)
            tux.set_size_request(64, 76)
            tux.set_halign(Gtk.Align.END)
            tux.set_valign(Gtk.Align.START)
            overlay.add_overlay(tux)

        drag = Gtk.GestureDrag()
        drag.connect("drag-update", self.on_drag, win)
        overlay.add_controller(drag)

        win.set_child(overlay)
        self.load_library()
        win.present()

    def on_drag(self, gesture, dx, dy, win):
        # Wayland compositors control placement; this is a no-op there
        # and moves the window on X11 via the surface if possible.
        surface = win.get_surface()
        if surface is not None and hasattr(surface, "move"):
            surface.move(int(dx), int(dy))

    def load_library(self):
        folder = os.path.expanduser("~/Videos/istripper")
        exts = (".mp4", ".webm", ".mkv", ".mov", ".avi")
        if os.path.isdir(folder):
            self.playlist = [
                os.path.join(folder, f)
                for f in sorted(os.listdir(folder))
                if f.lower().endswith(exts)
            ]
        if self.playlist:
            self.play(self.playlist[0])

    def play(self, path):
        self.video.set_file(Gio.File.new_for_path(path))
        stream = self.video.get_media_stream()
        if stream is not None:
            stream.set_loop(True)
            stream.play()

    def on_next(self, *_):
        if self.playlist:
            self.index = (self.index + 1) % len(self.playlist)
            self.play(self.playlist[self.index])

    def on_open(self, *_):
        dialog = Gtk.FileDialog(title="Wybierz show")
        dialog.open(self.props.active_window, None, self.on_open_done)

    def on_open_done(self, dialog, result):
        try:
            f = dialog.open_finish(result)
        except GLib.Error:
            return
        if f is not None:
            self.play(f.get_path())


if __name__ == "__main__":
    if "--help" in sys.argv:
        print("istripper-native: natywny odtwarzacz desktopowy (GTK4).")
        print("Shows wrzuć do ~/Videos/istripper albo otwórz przyciskiem.")
        raise SystemExit(0)
    raise SystemExit(Player().run(sys.argv))
