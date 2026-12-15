#!/usr/bin/env python3
"""macro-hy.sh'in arka plan süreci: sanal klavye + fare oluşturur.
  SIGUSR1   (ALT + orta tık):   W + D + sol tık basılı tut / bırak
  SIGUSR2   (SHIFT + orta tık): sadece sol tık basılı tut / bırak
  SIGRTMIN+1 (üst yan tuş):     sol tık tutuluyorsa her şeyi bırak; değilse
                                her şeyi bırak, 1'e bas, sol tıkı basılı tut
  SIGRTMIN+2 (alt yan tuş):     2'ye bas, sonra SHIFT + sağ tık (tek sefer)
SIGTERM'de basılı ne varsa bırakıp çıkar (takılı tuş kalmasın).

Klavye ve fare ayrı aygıt: libinput, tuş + fare tuşunu tek aygıtta
görünce fareyi tanımayabiliyor.
"""
import signal
import time

from evdev import UInput, ecodes as e

HOLD_KEYS = [e.KEY_W, e.KEY_D]
GAP = 0.04  # tuşlar arası bekleme: oyunlar çok kısa basışı kaçırabiliyor

kb = UInput(
    {e.EV_KEY: HOLD_KEYS + [e.KEY_1, e.KEY_2, e.KEY_LEFTSHIFT]},
    name="macro-hy keyboard",
)
mouse = UInput(
    {e.EV_KEY: [e.BTN_LEFT, e.BTN_RIGHT, e.BTN_MIDDLE], e.EV_REL: [e.REL_X, e.REL_Y]},
    name="macro-hy mouse",
)
held_wd = False     # ALT + orta tık makrosu
held_click = False  # SHIFT + orta tık / üst yan tuş makrosu


def apply():
    # İki makro da sol tıkı kullanıyor: biri açıkken öteki kapanınca bırakılmasın
    for code in HOLD_KEYS:
        kb.write(e.EV_KEY, code, int(held_wd))
    kb.syn()
    mouse.write(e.EV_KEY, e.BTN_LEFT, int(held_wd or held_click))
    mouse.syn()


def send(dev, code, value):
    dev.write(e.EV_KEY, code, value)
    dev.syn()
    time.sleep(GAP)


def tap(dev, code):
    send(dev, code, 1)
    send(dev, code, 0)


def toggle_wd(*_):
    global held_wd
    held_wd = not held_wd
    apply()


def toggle_click(*_):
    global held_click
    held_click = not held_click
    apply()


def slot1_click(*_):
    global held_wd, held_click
    was_holding = held_click
    held_wd = held_click = False
    apply()
    if was_holding:
        return
    time.sleep(GAP)
    tap(kb, e.KEY_1)
    held_click = True
    apply()


def slot2_shift_right(*_):
    tap(kb, e.KEY_2)
    send(kb, e.KEY_LEFTSHIFT, 1)
    tap(mouse, e.BTN_RIGHT)
    send(kb, e.KEY_LEFTSHIFT, 0)


def stop(*_):
    global held_wd, held_click
    held_wd = held_click = False
    apply()
    send(kb, e.KEY_LEFTSHIFT, 0)
    kb.close()
    mouse.close()
    raise SystemExit


signal.signal(signal.SIGUSR1, toggle_wd)
signal.signal(signal.SIGUSR2, toggle_click)
signal.signal(signal.SIGRTMIN + 1, slot1_click)
signal.signal(signal.SIGRTMIN + 2, slot2_shift_right)
signal.signal(signal.SIGTERM, stop)
signal.signal(signal.SIGINT, stop)
while True:
    signal.pause()
