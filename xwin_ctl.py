#!/usr/bin/env python3
"""Raise/reposition X11 windows via ctypes Xlib (no wmctrl/xdotool needed)."""
import sys
import ctypes

XID = ctypes.c_ulong
libX11 = ctypes.CDLL("libX11.so.6")
libX11.XOpenDisplay.restype = ctypes.c_void_p
libX11.XOpenDisplay.argtypes = [ctypes.c_char_p]
libX11.XDefaultScreen.argtypes = [ctypes.c_void_p]
libX11.XRaiseWindow.argtypes = [ctypes.c_void_p, XID]
libX11.XMoveResizeWindow.argtypes = [ctypes.c_void_p, XID, ctypes.c_int, ctypes.c_int, ctypes.c_uint, ctypes.c_uint]
libX11.XMoveWindow.argtypes = [ctypes.c_void_p, XID, ctypes.c_int, ctypes.c_int]
libX11.XFlush.argtypes = [ctypes.c_void_p]
libX11.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]

def main():
    # usage: xwin_ctl.py <hex_window_id> <x> <y> [w] [h]
    win = int(sys.argv[1], 16)
    x, y = int(sys.argv[2]), int(sys.argv[3])
    w = int(sys.argv[4]) if len(sys.argv) > 4 else None
    h = int(sys.argv[5]) if len(sys.argv) > 5 else None
    d = libX11.XOpenDisplay(None)
    if not d:
        print("cannot open display"); sys.exit(1)
    if w and h:
        libX11.XMoveResizeWindow(d, win, x, y, w, h)
    else:
        libX11.XMoveWindow(d, win, x, y)
    libX11.XRaiseWindow(d, win)
    libX11.XSync(d, 0)
    libX11.XFlush(d)
    print(f"moved win {sys.argv[1]} to +{x}+{y}" + (f" {w}x{h}" if w else ""))

if __name__ == "__main__":
    main()
