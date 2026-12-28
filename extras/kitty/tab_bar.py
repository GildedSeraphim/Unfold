"""Tabs like the workspaces in unfold's bar: a coloured square with a number.
The one you're on opens out to show its name."""

import os
import re

INK = 0x120C20
STATE = os.path.join(os.environ.get('XDG_STATE_HOME') or os.path.expanduser('~/.local/state'), 'unfold', 'borders.lua')

# In the same order as the workspaces. unfold writes them down when they change.
colours = [0xFF6B97, 0xFF8F4A, 0xFFD23F, 0x4FE0A0, 0x58B4FF]
read_at = 0.0


def refresh():
    global colours, read_at
    try:
        changed = os.stat(STATE).st_mtime
        if changed == read_at:
            return
        read_at = changed
        with open(STATE) as file:
            found = re.findall(r'"([0-9A-Fa-f]{6})"', file.read())
        if len(found) == 5:
            colours = [int(one, 16) for one in found]
    except OSError:
        pass


def rgb(colour):
    return (colour << 8) | 2


def draw_tab(draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data):
    if index == 1:
        refresh()
        # The left margin copies whatever's in the first cell, so that has to be empty
        screen.cursor.bg = 0
        screen.draw(' ')
    screen.cursor.fg = rgb(INK)
    screen.cursor.bg = rgb(0xFF5A5A if tab.needs_attention and not tab.is_active else colours[(index - 1) % 5])
    screen.cursor.bold = True
    screen.cursor.italic = False

    text = f' {index} '
    if tab.is_active:
        # Leaves room for the space after it, and the gaps around it
        room = min(32, max_tab_length - len(text) - 3)
        name = ' '.join(tab.title.split())
        if room > 3:
            text += (name if len(name) <= room else name[:room - 1] + '…') + ' '
    screen.draw(text)
    end = screen.cursor.x

    screen.cursor.fg = screen.cursor.bg = 0
    screen.cursor.bold = False
    if not is_last:
        screen.draw(' ')
    return end
