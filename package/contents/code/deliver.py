"""Copies the text on standard input and, if asked, pastes it in the active window.

    deliver.py <paste|copy|authorize> <file for the permission's token>

Klipper holds the text. The paste is Shift+Insert, pressed through the desktop
portal for remote control: KDE asks for permission once, for the keyboard only.
`authorize` asks for it and presses nothing. Exits with 7 when the text was
copied but not pasted.
"""
import os
import sys
import time

from jeepney import DBusAddress, MatchRule, message_bus, new_method_call
from jeepney.io.blocking import Proxy, open_dbus_connection
from jeepney.wrappers import unwrap_msg

PORTAL = "/org/freedesktop/portal/desktop"
REMOTE = DBusAddress(PORTAL, "org.freedesktop.portal.Desktop", "org.freedesktop.portal.RemoteDesktop")
KLIPPER = DBusAddress("/klipper", "org.kde.klipper", "org.kde.klipper.klipper")
KEYBOARD = 1
KEEP_UNTIL_REVOKED = 2
SHIFT, INSERT = 42, 110  # evdev codes: the same on every keyboard layout


class Portal:
    def __init__(self, bus):
        self.bus = bus
        self.sender = bus.unique_name[1:].replace(".", "_")

    def call(self, method, signature, *args):
        return unwrap_msg(self.bus.send_and_get_reply(
            new_method_call(REMOTE, method, signature, args), timeout=10))

    def request(self, method, signature, *args, options, wait=10):
        """Calls a method whose answer comes later, in a Response signal."""
        token = f"tinyasr{os.getpid()}_{method}"
        rule = MatchRule(type="signal", interface="org.freedesktop.portal.Request", member="Response",
                         path=f"{PORTAL}/request/{self.sender}/{token}")
        Proxy(message_bus, self.bus).AddMatch(rule)
        with self.bus.filter(rule) as answers:
            self.call(method, signature, *args, {**options, "handle_token": ("s", token)})
            code, results = self.bus.recv_until_filtered(answers, timeout=wait).body
        if code != 0:
            raise PermissionError(f"{method}: refused")
        return {name: value for name, (_, value) in results.items()}


def press_paste(bus, token_file, press):
    portal = Portal(bus)
    session = portal.request("CreateSession", "a{sv}", options={
        "session_handle_token": ("s", f"tinyasr{os.getpid()}")})["session_handle"]
    try:
        devices = {"types": ("u", KEYBOARD), "persist_mode": ("u", KEEP_UNTIL_REVOKED)}
        if os.path.exists(token_file):
            with open(token_file) as file:
                devices["restore_token"] = ("s", file.read())
        portal.request("SelectDevices", "oa{sv}", session, options=devices)
        started = portal.request("Start", "osa{sv}", session, "", options={}, wait=120)
        if token := started.get("restore_token"):
            with open(os.open(token_file, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as file:
                file.write(token)
        if not started.get("devices", 0) & KEYBOARD:
            raise PermissionError("no access to the keyboard")
        if press:
            for key, state in ((SHIFT, 1), (INSERT, 1), (INSERT, 0), (SHIFT, 0)):
                portal.call("NotifyKeyboardKeycode", "oa{sv}iu", session, {}, key, state)
                time.sleep(0.02)
            time.sleep(0.1)
    finally:
        close = DBusAddress(session, REMOTE.bus_name, "org.freedesktop.portal.Session")
        bus.send_and_get_reply(new_method_call(close, "Close"), timeout=5)


def main():
    finish, token_file = sys.argv[1:]
    with open_dbus_connection(bus="SESSION") as bus:
        if finish != "authorize":
            text = sys.stdin.read()
            unwrap_msg(bus.send_and_get_reply(
                new_method_call(KLIPPER, "setClipboardContents", "s", (text,)), timeout=5))
        if finish != "copy":
            try:
                press_paste(bus, token_file, press=finish == "paste")
            except Exception as error:
                print(f"{type(error).__name__}: {error}", file=sys.stderr)
                sys.exit(7)


main()
