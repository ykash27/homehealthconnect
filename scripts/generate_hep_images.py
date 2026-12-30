#!/usr/bin/env python3
"""Generate consistent clinical HEP illustrations for HomeHealth Connect."""
from __future__ import annotations

import os
from pathlib import Path

OUT = Path(os.environ.get("HEP_OUT", "/tmp/hep-svg"))
SKIN = "#E2B089"
SKIN_DK = "#C9946C"
SHIRT = "#0F9D8A"
SHIRT_DK = "#0B7A6C"
PANTS = "#234E70"
SHOE = "#1E293B"
MOVE = "#E07A2F"
MOVE_DK = "#C45F16"
ARROW = "#0B6E63"
EQ = "#64748B"
EQ_DK = "#334155"
BAND = "#2563EB"
BG = "#EAF1F8"
FLOOR = "#D5E0EC"
CAPTION = "#0F2744"
WHITE = "#FFFFFF"


POSITIONS = {
    "sh1": "Leaning on table",
    "sh2": "Standing at wall",
    "sh3": "Standing",
    "sh4": "Standing",
    "sh5": "Standing with band",
    "sh6": "Standing",
    "sh7": "Side-lying",
    "sh8": "Standing at counter",
    "sh9": "Standing with band",
    "sh10": "Lying face down",
    "sh11": "Standing",
    "sh12": "Standing with cane",
    "el1": "Seated at table",
    "el2": "Standing with hammer",
    "el3": "Standing with weight",
    "el4": "Seated",
    "el5": "Standing",
    "el6": "Standing",
    "w1": "Forearm on table",
    "w2": "Forearm on table",
    "w3": "Hand with putty",
    "w4": "Hand positions",
    "w5": "Hand on table",
    "w6": "Hand",
    "w7": "Hand with ball",
    "w8": "Standing",
    "w9": "Forearm on table",
    "n1": "Standing",
    "n2": "Standing",
    "n3": "Seated or standing",
    "n4": "Standing",
    "n5": "Standing",
    "n6": "Standing",
    "n7": "Standing",
    "tr1": "Seated",
    "tr2": "Lying on back",
    "tr3": "Lying on back",
    "tr4": "Seated",
    "tr5": "Hands and knees",
    "tr6": "Standing at counter",
    "tr7": "Lying on back",
    "tr8": "Hands and knees",
    "tr9": "Lying on back",
    "tr10": "Lying on back",
    "h1": "Side-lying",
    "h2": "Lying on back",
    "h3": "Standing at counter",
    "h4": "Standing at counter",
    "h5": "Side-lying",
    "h6": "Standing at counter",
    "h7": "Standing at counter",
    "h8": "Lying on back",
    "h9": "Lying on back",
    "h10": "Standing with band",
    "h11": "Lying on back",
    "k1": "Lying on back",
    "k2": "Lying on back",
    "k3": "Seated",
    "k4": "Standing at counter",
    "k5": "Back against wall",
    "k6": "Standing at step",
    "k7": "Standing at counter",
    "k8": "Standing with band",
    "k9": "Lying on back",
    "k10": "Lying face down",
    "k11": "Seated",
    "a1": "Lying, leg elevated",
    "a2": "Seated",
    "a3": "Seated",
    "a4": "Standing at wall",
    "a5": "Standing at wall",
    "a6": "Seated",
    "a7": "Standing at wall",
    "a8": "Seated with band",
    "a9": "Standing at counter",
    "a10": "Standing on board",
    "b1": "Standing on one leg",
    "b2": "Standing at counter",
    "b3": "Seated to standing",
    "b4": "Standing heel-to-toe",
    "b5": "Walking heel-to-toe",
    "b6": "Standing sideways",
    "b7": "Standing, eyes closed",
    "b8": "Standing on foam",
    "fb1": "Seated to standing",
    "fb2": "Standing march",
    "fb3": "Standing on one leg",
    "fb4": "Walking",
    "fb5": "Stairs with rail",
    "c1": "Cue cards",
    "c2": "Kitchen",
    "c3": "Pill organizer",
    "c4": "Seated dressing",
    "c5": "4 Ps",
    "c6": "Upper-body tasks",
    "c7": "Bed to chair",
    "c8": "Home walk-through",
    "br1": "Seated",
    "br2": "Pursed lips",
    "br3": "Incentive spirometer",
    "br4": "Breathing cycle",
    "br5": "Seated",
    "br6": "Box pattern",
    "br7": "Seated",
}


def svg_wrap(name: str, body: str, position: str = "") -> str:
    safe = (
        name.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
    )
    badge = ""
    if position:
        width = max(120, 11 * len(position) + 28)
        badge = (
            f'<rect x="16" y="14" width="{width}" height="30" rx="10" fill="#0F2744"/>'
            f'<text x="{16 + width/2}" y="35" text-anchor="middle" font-family="DM Sans, Arial, sans-serif" '
            f'font-size="14" font-weight="700" fill="#FFFFFF">{position}</text>'
        )
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="600" height="400" viewBox="0 0 600 400" role="img" aria-label="{safe}">
  <rect width="600" height="400" fill="{BG}"/>
  <rect y="318" width="600" height="82" fill="{FLOOR}"/>
  {body}
  {badge}
  <rect y="352" width="600" height="48" fill="{CAPTION}"/>
  <text x="300" y="382" text-anchor="middle" font-family="DM Sans, Arial, sans-serif" font-size="20" font-weight="700" fill="{WHITE}">{safe}</text>
</svg>
'''


def head(x, y, r=22, look="front"):
    eye = ""
    if look == "front":
        eye = f'<circle cx="{x-7}" cy="{y-2}" r="2.2" fill="#334155"/><circle cx="{x+7}" cy="{y-2}" r="2.2" fill="#334155"/>'
    elif look == "side":
        eye = f'<circle cx="{x+8}" cy="{y-2}" r="2.2" fill="#334155"/>'
    elif look == "closed":
        eye = f'<path d="M{x-12} {y-2} q5 4 10 0 M{x+2} {y-2} q5 4 10 0" stroke="#334155" stroke-width="2" fill="none"/>'
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{SKIN}" stroke="{SKIN_DK}" stroke-width="1.5"/>{eye}'


def torso(x, y, w=54, h=78, color=SHIRT):
    return f'<rect x="{x-w/2}" y="{y}" width="{w}" height="{h}" rx="16" fill="{color}"/>'


def limb(x1, y1, x2, y2, color=SKIN, w=16):
    return (
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" '
        f'stroke-width="{w}" stroke-linecap="round"/>'
    )


def joint(x, y, r=7, color=SKIN):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>'


def foot(x, y, facing="right", color=SHOE):
    if facing == "right":
        return f'<ellipse cx="{x+10}" cy="{y}" rx="16" ry="7" fill="{color}"/>'
    if facing == "left":
        return f'<ellipse cx="{x-10}" cy="{y}" rx="16" ry="7" fill="{color}"/>'
    return f'<ellipse cx="{x}" cy="{y}" rx="10" ry="7" fill="{color}"/>'


def hand(x, y, color=SKIN):
    return f'<circle cx="{x}" cy="{y}" r="8" fill="{color}"/>'


def arrow(x1, y1, x2, y2, color=ARROW):
    return (
        f'<defs><marker id="ah{int(x1)}{int(y1)}{int(x2)}{int(y2)}" markerWidth="8" markerHeight="8" '
        f'refX="6" refY="3" orient="auto"><path d="M0,0 L6,3 L0,6 Z" fill="{color}"/></marker></defs>'
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="3.5" '
        f'marker-end="url(#ah{int(x1)}{int(y1)}{int(x2)}{int(y2)})"/>'
    )


def circle_arrow(cx, cy, r=22):
    return (
        f'<path d="M{cx+r} {cy} a{r} {r} 0 1 1 -8 -16" fill="none" stroke="{ARROW}" stroke-width="3"/>'
        f'<polygon points="{cx+r-8},{cy-16} {cx+r+2},{cy-10} {cx+r-2},{cy-24}" fill="{ARROW}"/>'
    )


def wall(x=470):
    return f'<rect x="{x}" y="40" width="18" height="278" fill="#94A3B8"/><rect x="{x}" y="40" width="6" height="278" fill="#CBD5E1"/>'


def table(x=70, y=210, w=180):
    return (
        f'<rect x="{x}" y="{y}" width="{w}" height="12" rx="3" fill="#94A3B8"/>'
        f'<rect x="{x+12}" y="{y+12}" width="10" height="96" fill="#64748B"/>'
        f'<rect x="{x+w-22}" y="{y+12}" width="10" height="96" fill="#64748B"/>'
    )


def chair(x=250, y=210):
    return (
        f'<rect x="{x}" y="{y}" width="90" height="12" rx="3" fill="#94A3B8"/>'
        f'<rect x="{x+78}" y="{y-70}" width="12" height="82" rx="3" fill="#94A3B8"/>'
        f'<rect x="{x+8}" y="{y+12}" width="10" height="96" fill="#64748B"/>'
        f'<rect x="{x+70}" y="{y+12}" width="10" height="96" fill="#64748B"/>'
    )


def bed(x=80, y=230, w=400):
    return (
        f'<rect x="{x}" y="{y}" width="{w}" height="18" rx="4" fill="#CBD5E1"/>'
        f'<rect x="{x}" y="{y+18}" width="14" height="70" fill="#94A3B8"/>'
        f'<rect x="{x+w-14}" y="{y+18}" width="14" height="70" fill="#94A3B8"/>'
        f'<rect x="{x+20}" y="{y-18}" width="70" height="18" rx="6" fill="#E2E8F0"/>'
    )


def counter(x=360):
    return (
        f'<rect x="{x}" y="200" width="160" height="14" rx="3" fill="#94A3B8"/>'
        f'<rect x="{x+10}" y="214" width="140" height="104" fill="#CBD5E1"/>'
    )


def band_line(x1, y1, x2, y2):
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{BAND}" stroke-width="6" stroke-linecap="round"/>'


def door_anchor(x=90, y=200):
    return (
        f'<rect x="{x}" y="50" width="16" height="268" fill="#94A3B8"/>'
        f'<circle cx="{x+22}" cy="{y}" r="7" fill="#334155"/>'
    )


# ---------- generic posed figures ----------

def stand_front(cx=300, highlight=None):
    # highlight: left_arm, right_arm, left_leg, right_leg
    la = MOVE if highlight == "left_arm" else SKIN
    ra = MOVE if highlight == "right_arm" else SKIN
    ll = MOVE if highlight == "left_leg" else PANTS
    rl = MOVE if highlight == "right_leg" else PANTS
    return "".join([
        head(cx, 88),
        torso(cx, 112),
        limb(cx - 22, 128, cx - 58, 188, la),
        limb(cx + 22, 128, cx + 58, 188, ra),
        hand(cx - 58, 196, la),
        hand(cx + 58, 196, ra),
        limb(cx - 14, 190, cx - 18, 268, ll, 18),
        limb(cx + 14, 190, cx + 18, 268, rl, 18),
        foot(cx - 18, 278, "front"),
        foot(cx + 18, 278, "front"),
    ])


def stand_side(cx=280, facing="right", highlight=None):
    arm = MOVE if highlight == "arm" else SKIN
    leg = MOVE if highlight == "leg" else PANTS
    s = 1 if facing == "right" else -1
    return "".join([
        head(cx, 88, look="side"),
        torso(cx, 112, 46, 78),
        limb(cx, 128, cx + 8 * s, 190, arm),
        hand(cx + 10 * s, 198, arm),
        limb(cx - 4, 190, cx - 6, 268, PANTS, 18),
        limb(cx + 8, 190, cx + 10, 268, leg, 18),
        foot(cx - 4, 278, facing),
        foot(cx + 12, 278, facing),
    ])


SCENES = {}


def scene(eid):
    def deco(fn):
        SCENES[eid] = fn
        return fn
    return deco


# ── SHOULDER ──────────────────────────────────────────────
@scene("sh1")
def _():
    # pendulum: lean on table, affected arm hanging, circles
    return "".join([
        table(70, 200, 170),
        head(250, 118, look="side"),
        torso(268, 140, 50, 70),
        limb(230, 168, 168, 208, SKIN),  # supporting arm on table
        hand(160, 210),
        limb(286, 168, 292, 250, MOVE),  # hanging arm
        hand(294, 258, MOVE),
        circle_arrow(294, 278, 18),
        limb(250, 210, 236, 278, PANTS, 18),
        limb(286, 210, 300, 278, PANTS, 18),
        foot(236, 288, "left"),
        foot(300, 288, "right"),
        arrow(330, 250, 330, 210),
    ])


@scene("sh2")
def _():
    return "".join([
        wall(430),
        stand_side(300, "right"),
        limb(300, 130, 400, 150, MOVE),  # arm walking up wall
        hand(418, 148, MOVE),
        arrow(400, 190, 418, 120),
    ])


@scene("sh3")
def _():
    return "".join([
        head(300, 88),
        torso(300, 112),
        limb(278, 128, 250, 188, SKIN),
        hand(246, 196),
        limb(322, 128, 338, 70, MOVE),  # arm flexed overhead
        hand(342, 58, MOVE),
        limb(286, 190, 282, 268, PANTS, 18),
        limb(314, 190, 318, 268, PANTS, 18),
        foot(282, 278, "front"),
        foot(318, 278, "front"),
        arrow(370, 180, 370, 70),
    ])


@scene("sh4")
def _():
    return "".join([
        head(300, 88),
        torso(300, 112),
        limb(278, 128, 250, 188, SKIN),
        hand(246, 196),
        limb(322, 128, 410, 128, MOVE),  # abduction to shoulder height
        hand(422, 128, MOVE),
        limb(286, 190, 282, 268, PANTS, 18),
        limb(314, 190, 318, 268, PANTS, 18),
        foot(282, 278, "front"),
        foot(318, 278, "front"),
        arrow(360, 168, 420, 140),
    ])


@scene("sh5")
def _():
    return "".join([
        door_anchor(80, 188),
        band_line(108, 188, 250, 188),
        head(300, 88, look="side"),
        torso(300, 112, 46, 78),
        limb(300, 140, 300, 188, MOVE),  # elbow pinned
        limb(300, 188, 258, 188, MOVE),  # forearm rotating out
        hand(248, 188, MOVE),
        limb(296, 190, 292, 268, PANTS, 18),
        limb(312, 190, 318, 268, PANTS, 18),
        foot(292, 278, "right"),
        foot(318, 278, "right"),
        arrow(248, 160, 230, 140),
    ])


@scene("sh6")
def _():
    return "".join([
        head(300, 88),
        f'<rect x="268" y="112" width="64" height="78" rx="16" fill="{SHIRT}"/>',
        # shoulder blades squeezed
        f'<ellipse cx="286" cy="148" rx="10" ry="16" fill="{SHIRT_DK}"/>',
        f'<ellipse cx="314" cy="148" rx="10" ry="16" fill="{SHIRT_DK}"/>',
        limb(276, 128, 248, 188, SKIN),
        limb(324, 128, 352, 188, SKIN),
        hand(244, 196),
        hand(356, 196),
        limb(286, 190, 282, 268, PANTS, 18),
        limb(314, 190, 318, 268, PANTS, 18),
        foot(282, 278, "front"),
        foot(318, 278, "front"),
        arrow(250, 140, 286, 148),
        arrow(350, 140, 314, 148),
    ])


@scene("sh7")
def _():
    return "".join([
        bed(90, 250, 420),
        # side lying
        head(150, 188, look="side"),
        f'<rect x="170" y="198" width="150" height="46" rx="16" fill="{SHIRT}"/>',
        limb(190, 210, 210, 168, MOVE),  # top arm 90 deg
        limb(210, 168, 250, 188, MOVE),
        hand(258, 192, MOVE),
        limb(300, 220, 360, 214, PANTS, 18),
        limb(360, 214, 410, 220, PANTS, 16),
        foot(424, 224, "right"),
        arrow(250, 168, 250, 200),
    ])


@scene("sh8")
def _():
    return "".join([
        counter(300),
        f'<rect x="318" y="188" width="70" height="14" rx="4" fill="#F8FAFC" stroke="#94A3B8"/>',  # towel
        head(220, 120, look="side"),
        torso(230, 142, 46, 70),
        limb(248, 168, 330, 196, MOVE),
        hand(348, 196, MOVE),
        limb(214, 212, 200, 278, PANTS, 18),
        limb(246, 212, 258, 278, PANTS, 18),
        foot(200, 288, "left"),
        foot(258, 288, "right"),
        arrow(360, 176, 430, 176),
    ])


@scene("sh9")
def _():
    return "".join([
        door_anchor(500, 188),
        f'<rect x="484" y="50" width="16" height="268" fill="#94A3B8"/>',
        f'<circle cx="486" cy="188" r="7" fill="#334155"/>',
        band_line(478, 188, 330, 188),
        head(280, 88, look="side"),
        torso(280, 112, 46, 78),
        limb(280, 140, 280, 188, MOVE),
        limb(280, 188, 330, 188, MOVE),
        hand(340, 188, MOVE),
        limb(270, 190, 266, 268, PANTS, 18),
        limb(292, 190, 296, 268, PANTS, 18),
        foot(266, 278, "left"),
        foot(296, 278, "right"),
        arrow(340, 160, 310, 150),
    ])


@scene("sh10")
def _():
    return "".join([
        bed(80, 250, 430),
        # prone, arm hanging then lifted
        head(150, 214, look="side"),
        f'<rect x="170" y="214" width="180" height="40" rx="14" fill="{SHIRT}"/>',
        limb(250, 230, 250, 300, SKIN),
        limb(250, 300, 310, 250, MOVE),
        hand(318, 244, MOVE),
        limb(340, 230, 410, 232, PANTS, 18),
        foot(424, 236, "right"),
        arrow(300, 280, 330, 230),
    ])


@scene("sh11")
def _():
    return "".join([
        stand_front(280),
        limb(302, 128, 250, 200, MOVE),  # start across body
        hand(242, 208, MOVE),
        f'<path d="M250 200 Q300 140 390 90" fill="none" stroke="{MOVE}" stroke-width="10" stroke-linecap="round" opacity="0.55"/>',
        hand(398, 84, MOVE),
        arrow(270, 180, 370, 100),
    ])


@scene("sh12")
def _():
    return "".join([
        head(300, 88),
        torso(300, 112),
        limb(278, 128, 250, 70, SKIN),
        limb(322, 128, 350, 70, MOVE),
        f'<line x1="242" y1="62" x2="360" y2="62" stroke="#92400E" stroke-width="8" stroke-linecap="round"/>',  # cane
        hand(242, 62),
        hand(360, 62, MOVE),
        limb(286, 190, 282, 268, PANTS, 18),
        limb(314, 190, 318, 268, PANTS, 18),
        foot(282, 278, "front"),
        foot(318, 278, "front"),
        arrow(300, 90, 300, 48),
    ])


# ── ELBOW ──────────────────────────────────────────────
@scene("el1")
def _():
    return "".join([
        table(80, 220, 200),
        head(250, 100, look="side"),
        torso(260, 122, 46, 78),
        limb(278, 150, 300, 214, MOVE),
        limb(300, 214, 250, 168, MOVE),
        hand(242, 160, MOVE),
        limb(246, 200, 236, 278, PANTS, 18),
        limb(276, 200, 286, 278, PANTS, 18),
        foot(236, 288, "left"),
        foot(286, 288, "right"),
        arrow(330, 210, 300, 160),
    ])


@scene("el2")
def _():
    return "".join([
        head(280, 90, look="side"),
        torso(280, 112, 46, 78),
        limb(280, 140, 280, 190, SKIN),
        limb(280, 190, 350, 190, MOVE),
        f'<rect x="348" y="168" width="14" height="50" rx="3" fill="#92400E"/>',  # hammer handle
        f'<rect x="336" y="158" width="38" height="16" rx="3" fill="#64748B"/>',
        limb(266, 190, 262, 268, PANTS, 18),
        limb(294, 190, 298, 268, PANTS, 18),
        foot(262, 278, "left"),
        foot(298, 278, "right"),
        circle_arrow(368, 190, 20),
    ])


@scene("el3")
def _():
    return "".join([
        head(300, 88, look="side"),
        torso(300, 112, 46, 78),
        limb(300, 140, 300, 200, MOVE),
        limb(300, 200, 300, 148, MOVE),
        f'<rect x="286" y="128" width="28" height="16" rx="4" fill="#334155"/>',  # light weight
        hand(300, 140, MOVE),
        limb(286, 190, 282, 268, PANTS, 18),
        limb(314, 190, 318, 268, PANTS, 18),
        foot(282, 278, "front"),
        foot(318, 278, "front"),
        arrow(340, 190, 340, 140),
    ])


@scene("el4")
def _():
    return "".join([
        chair(250, 230),
        head(290, 108),
        torso(290, 130, 50, 72),
        limb(278, 150, 250, 188, SKIN),
        limb(314, 148, 330, 88, MOVE),
        limb(330, 88, 300, 120, MOVE),
        hand(292, 126, MOVE),
        f'<rect x="318" y="70" width="24" height="14" rx="3" fill="#334155"/>',
        limb(276, 202, 268, 250, PANTS, 16),
        limb(304, 202, 318, 250, PANTS, 16),
        arrow(360, 120, 340, 80),
    ])


@scene("el5")
def _():
    return "".join([
        head(250, 90, look="side"),
        torso(250, 112, 46, 78),
        limb(268, 140, 360, 150, MOVE),
        limb(360, 150, 390, 176, MOVE),
        hand(398, 182, MOVE),
        limb(250, 150, 360, 168, SKIN),  # other hand pressing
        hand(372, 176),
        limb(236, 190, 232, 268, PANTS, 18),
        limb(264, 190, 268, 268, PANTS, 18),
        foot(232, 278, "left"),
        foot(268, 278, "right"),
        arrow(400, 150, 410, 190),
    ])


@scene("el6")
def _():
    return "".join([
        head(250, 90, look="side"),
        torso(250, 112, 46, 78),
        limb(268, 140, 360, 150, MOVE),
        limb(360, 150, 392, 128, MOVE),
        hand(400, 120, MOVE),
        limb(250, 150, 356, 140, SKIN),
        hand(368, 128),
        limb(236, 190, 232, 268, PANTS, 18),
        limb(264, 190, 268, 268, PANTS, 18),
        foot(232, 278, "left"),
        foot(268, 278, "right"),
        arrow(410, 150, 418, 112),
    ])


# ── WRIST / HAND ──────────────────────────────────────────────
def forearm_table():
    return "".join([
        table(70, 230, 260),
        f'<rect x="150" y="206" width="150" height="24" rx="10" fill="{SKIN}"/>',
    ])


@scene("w1")
def _():
    return "".join([
        forearm_table(),
        f'<rect x="300" y="188" width="28" height="50" rx="10" fill="{MOVE}"/>',  # hand up extension
        hand(314, 176, MOVE),
        f'<rect x="300" y="248" width="28" height="46" rx="10" fill="{MOVE}" opacity="0.45"/>',
        arrow(360, 250, 360, 180),
        f'<circle cx="336" cy="214" r="10" fill="#334155"/>',  # light weight
    ])


@scene("w2")
def _():
    return "".join([
        forearm_table(),
        f'<rect x="292" y="196" width="22" height="48" rx="8" fill="{MOVE}"/>',
        f'<rect x="300" y="168" width="12" height="46" rx="3" fill="#92400E"/>',
        f'<rect x="286" y="158" width="40" height="16" rx="3" fill="#64748B"/>',
        arrow(350, 210, 350, 160),
        arrow(270, 210, 270, 250),
    ])


@scene("w3")
def _():
    return "".join([
        f'<ellipse cx="300" cy="200" rx="90" ry="70" fill="{SKIN}"/>',
        f'<circle cx="250" cy="150" r="16" fill="{MOVE}"/>',
        f'<circle cx="292" cy="128" r="16" fill="{MOVE}"/>',
        f'<circle cx="334" cy="140" r="16" fill="{MOVE}"/>',
        f'<circle cx="360" cy="176" r="16" fill="{MOVE}"/>',
        f'<circle cx="228" cy="196" r="18" fill="{SKIN_DK}"/>',
        f'<circle cx="300" cy="168" r="22" fill="#F59E0B"/>',  # putty
        f'<text x="300" y="300" text-anchor="middle" font-size="16" fill="#334155" font-family="Arial">Pinch putty thumb to each finger</text>',
    ])


@scene("w4")
def _():
    labels = [("Straight", 90), ("Hook", 200), ("Fist", 310), ("Flat fist", 420)]
    parts = []
    for i, (lab, x) in enumerate(labels):
        parts.append(f'<rect x="{x}" y="140" width="80" height="110" rx="12" fill="#F8FAFC" stroke="#CBD5E1"/>')
        if i == 0:
            parts.append(f'<rect x="{x+32}" y="160" width="16" height="70" rx="8" fill="{MOVE}"/>')
        elif i == 1:
            parts.append(f'<path d="M{x+28} 230 v-40 q0-20 20-20 h8" stroke="{MOVE}" stroke-width="14" fill="none" stroke-linecap="round"/>')
        elif i == 2:
            parts.append(f'<circle cx="{x+40}" cy="200" r="26" fill="{MOVE}"/>')
        else:
            parts.append(f'<rect x="{x+18}" y="176" width="44" height="50" rx="8" fill="{MOVE}"/>')
        parts.append(f'<text x="{x+40}" y="270" text-anchor="middle" font-size="13" fill="#334155" font-family="Arial">{lab}</text>')
    return "".join(parts)


@scene("w5")
def _():
    return "".join([
        table(120, 250, 360),
        f'<ellipse cx="300" cy="210" rx="70" ry="36" fill="{SKIN}"/>',
        limb(250, 200, 210, 168, MOVE, 12),
        limb(270, 186, 250, 150, MOVE, 12),
        limb(300, 178, 300, 140, MOVE, 12),
        limb(330, 186, 350, 150, MOVE, 12),
        limb(350, 200, 390, 168, MOVE, 12),
        f'<ellipse cx="300" cy="150" rx="80" ry="10" fill="none" stroke="{BAND}" stroke-width="4"/>',
        arrow(210, 150, 190, 130),
        arrow(390, 150, 410, 130),
    ])


@scene("w6")
def _():
    return "".join([
        f'<ellipse cx="300" cy="220" rx="80" ry="60" fill="{SKIN}"/>',
        f'<circle cx="250" cy="150" r="18" fill="{SKIN_DK}"/>',  # thumb
        f'<circle cx="292" cy="128" r="16" fill="{MOVE}"/>',
        f'<circle cx="334" cy="140" r="16" fill="{SKIN}"/>',
        f'<circle cx="360" cy="176" r="16" fill="{SKIN}"/>',
        f'<circle cx="270" cy="168" r="8" fill="{ARROW}"/>',
        arrow(250, 150, 286, 132),
    ])


@scene("w7")
def _():
    return "".join([
        f'<ellipse cx="300" cy="210" rx="70" ry="58" fill="{SKIN}"/>',
        f'<circle cx="300" cy="200" r="42" fill="#86EFAC"/>',  # foam ball
        f'<circle cx="300" cy="200" r="28" fill="#4ADE80"/>',
        f'<path d="M250 190 q-20 20 0 40" stroke="{MOVE}" stroke-width="16" fill="none" stroke-linecap="round"/>',
        f'<path d="M350 190 q20 20 0 40" stroke="{MOVE}" stroke-width="16" fill="none" stroke-linecap="round"/>',
        arrow(300, 140, 300, 168),
    ])


@scene("w8")
def _():
    return "".join([
        head(220, 100),
        torso(220, 122, 50, 78),
        limb(250, 150, 340, 170, MOVE),
        f'<rect x="338" y="150" width="70" height="28" rx="12" fill="{MOVE}"/>',
        # extended fingers and thumb
        limb(400, 150, 430, 132, MOVE, 10),
        limb(404, 160, 440, 160, MOVE, 10),
        limb(400, 172, 430, 188, MOVE, 10),
        limb(250, 128, 200, 90, SKIN),
        head(220, 100),  # redraw
        arrow(200, 90, 170, 70),  # head tilt away
        limb(206, 200, 196, 278, PANTS, 18),
        limb(236, 200, 246, 278, PANTS, 18),
        foot(196, 288, "left"),
        foot(246, 288, "right"),
    ])


@scene("w9")
def _():
    return "".join([
        forearm_table(),
        f'<circle cx="330" cy="210" r="22" fill="{MOVE}"/>',
        circle_arrow(330, 210, 34),
    ])


# ── NECK ──────────────────────────────────────────────
@scene("n1")
def _():
    return "".join([
        stand_front(300),
        f'<circle cx="300" cy="88" r="22" fill="{SKIN}"/>',
        arrow(340, 88, 300, 88),
        f'<text x="360" y="80" font-size="14" fill="#334155" font-family="Arial">chin back</text>',
    ])


@scene("n2")
def _():
    return "".join([
        stand_front(300),
        f'<circle cx="318" cy="88" r="22" fill="{SKIN}"/>',
        f'<circle cx="328" cy="86" r="2.2" fill="#334155"/>',
        arrow(300, 60, 340, 70),
    ])


@scene("n3")
def _():
    return "".join([
        stand_front(300),
        f'<g transform="rotate(22 300 88)"><circle cx="300" cy="88" r="22" fill="{SKIN}"/><circle cx="293" cy="86" r="2.2" fill="#334155"/><circle cx="307" cy="86" r="2.2" fill="#334155"/></g>',
        limb(322, 128, 318, 78, SKIN),
        hand(316, 70),
        arrow(340, 70, 330, 100),
    ])


@scene("n4")
def _():
    return "".join([
        stand_side(300, "right"),
        f'<g transform="rotate(-18 300 88)"><circle cx="300" cy="88" r="22" fill="{SKIN}"/><circle cx="310" cy="84" r="2.2" fill="#334155"/></g>',
        arrow(330, 70, 340, 50),
    ])


@scene("n5")
def _():
    return "".join([
        stand_front(300),
        limb(250, 160, 286, 100, SKIN),
        hand(292, 92),
        arrow(250, 88, 278, 88),
        f'<text x="360" y="90" font-size="14" fill="#334155" font-family="Arial">push, no motion</text>',
    ])


@scene("n6")
def _():
    return "".join([
        stand_side(300, "right"),
        f'<circle cx="292" cy="88" r="22" fill="{SKIN}"/>',
        f'<circle cx="302" cy="82" r="2.2" fill="#334155"/>',
        arrow(330, 100, 292, 88),
        arrow(310, 80, 318, 62),
    ])


@scene("n7")
def _():
    return "".join([
        stand_front(300),
        f'<g transform="rotate(18 300 88)"><circle cx="300" cy="88" r="22" fill="{SKIN}"/><circle cx="292" cy="86" r="2.2" fill="#334155"/><circle cx="308" cy="88" r="2.2" fill="#334155"/></g>',
        limb(250, 150, 276, 128, SKIN),
        hand(280, 124),
        arrow(340, 80, 350, 110),
    ])


# ── TRUNK ──────────────────────────────────────────────
@scene("tr1")
def _():
    return "".join([
        chair(250, 230),
        head(290, 108),
        torso(300, 130, 50, 70),
        limb(276, 150, 250, 176, SKIN),
        limb(324, 150, 350, 176, SKIN),
        # crossed arms
        limb(270, 156, 330, 168, MOVE),
        limb(330, 156, 270, 168, MOVE),
        limb(286, 200, 276, 250, PANTS, 16),
        limb(314, 200, 326, 250, PANTS, 16),
        arrow(350, 140, 380, 120),
    ])


@scene("tr2")
def _():
    return "".join([
        bed(70, 250, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        limb(250, 232, 300, 210, PANTS, 16),
        limb(300, 210, 300, 246, PANTS, 16),
        foot(312, 250, "right"),
        limb(250, 232, 310, 232, PANTS, 16),
        f'<path d="M190 248 q40 -16 80 0" fill="none" stroke="{MOVE}" stroke-width="6"/>',
        arrow(230, 200, 230, 230),
    ])


@scene("tr3")
def _():
    return "".join([
        bed(70, 270, 460),
        head(140, 230, look="side"),
        f'<rect x="168" y="200" width="150" height="36" rx="14" fill="{SHIRT}" transform="rotate(-18 240 218)"/>',
        limb(300, 214, 340, 200, MOVE, 16),
        limb(340, 200, 340, 266, PANTS, 16),
        foot(352, 270, "right"),
        limb(168, 236, 140, 266, SKIN),
        arrow(340, 250, 360, 200),
    ])


@scene("tr4")
def _():
    return "".join([
        chair(250, 230),
        head(290, 100),
        torso(290, 122, 50, 78),
        limb(266, 150, 250, 196, SKIN),
        limb(314, 150, 330, 196, SKIN),
        hand(248, 204),
        hand(332, 204),
        limb(276, 200, 270, 250, PANTS, 16),
        limb(304, 200, 360, 168, MOVE, 16),  # lifted knee
        foot(372, 168, "right"),
        arrow(360, 200, 370, 150),
    ])


@scene("tr5")
def _():
    return "".join([
        f'<rect x="160" y="250" width="280" height="18" rx="4" fill="#CBD5E1"/>',
        head(180, 188, look="side"),
        f'<rect x="200" y="188" width="140" height="36" rx="14" fill="{SHIRT}"/>',
        limb(210, 210, 200, 250, SKIN, 14),
        limb(330, 206, 400, 176, MOVE),  # arm reach
        hand(410, 170, MOVE),
        limb(320, 220, 390, 250, MOVE, 16),  # opposite leg
        foot(404, 254, "right"),
        limb(230, 220, 220, 250, PANTS, 16),
        arrow(360, 160, 420, 150),
    ])


@scene("tr6")
def _():
    return "".join([
        counter(400),
        head(280, 100),
        f'<g transform="rotate(18 280 160)"><rect x="253" y="122" width="54" height="78" rx="16" fill="{SHIRT}"/></g>',
        limb(258, 150, 230, 210, MOVE),
        hand(224, 218, MOVE),
        limb(300, 150, 390, 200, SKIN),
        limb(270, 200, 262, 278, PANTS, 18),
        limb(298, 200, 310, 278, PANTS, 18),
        foot(262, 288, "front"),
        foot(310, 288, "front"),
        arrow(230, 160, 210, 210),
    ])


@scene("tr7")
def _():
    return "".join([
        bed(70, 260, 460),
        head(150, 214, look="side"),
        f'<rect x="176" y="220" width="140" height="36" rx="14" fill="{SHIRT}"/>',
        limb(200, 220, 210, 150, SKIN),  # arms to ceiling
        limb(230, 220, 240, 150, SKIN),
        limb(300, 236, 340, 200, PANTS, 16),
        limb(340, 200, 370, 236, PANTS, 16),
        limb(300, 236, 390, 180, MOVE, 16),  # lowered opposite
        limb(210, 150, 150, 150, MOVE),
        arrow(150, 170, 140, 150),
        arrow(380, 200, 410, 230),
    ])


@scene("tr8")
def _():
    return "".join([
        f'<rect x="150" y="250" width="300" height="16" rx="4" fill="#CBD5E1"/>',
        # cat/cow: two small figures
        head(200, 176, look="side"),
        f'<path d="M220 196 q70 -28 140 0" fill="none" stroke="{SHIRT}" stroke-width="28" stroke-linecap="round"/>',
        limb(230, 210, 220, 250, SKIN, 12),
        limb(340, 210, 350, 250, PANTS, 14),
        f'<text x="280" y="160" font-size="14" fill="#334155" font-family="Arial">Cow</text>',
        head(430, 196, look="side"),
        f'<path d="M400 196 q40 28 80 0" fill="none" stroke="{MOVE}" stroke-width="28" stroke-linecap="round"/>',
        f'<text x="430" y="160" font-size="14" fill="#334155" font-family="Arial">Cat</text>',
        arrow(300, 130, 400, 150),
    ])


@scene("tr9")
def _():
    return "".join([
        f'<ellipse cx="300" cy="250" rx="70" ry="16" fill="#F8FAFC" stroke="#94A3B8" stroke-width="3"/>',  # roll
        head(180, 214, look="side"),
        f'<path d="M200 230 q100 -50 200 10" fill="none" stroke="{SHIRT}" stroke-width="30" stroke-linecap="round"/>',
        limb(210, 236, 170, 250, SKIN),
        limb(300, 200, 270, 176, MOVE),
        limb(300, 200, 330, 176, MOVE),
        arrow(300, 170, 300, 210),
    ])


@scene("tr10")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="180" height="40" rx="14" fill="{SHIRT}"/>',
        f'<rect x="230" y="196" width="50" height="18" rx="3" fill="#92400E"/>',  # book
        limb(340, 234, 420, 236, PANTS, 16),
        foot(434, 240, "right"),
        arrow(255, 190, 255, 160),
    ])


# ── HIP ──────────────────────────────────────────────
@scene("h1")
def _():
    # Front three-quarter view of a person lying on the LEFT side.
    # Bottom leg stays on the bed; top leg lifts. Both legs are visible so this
    # cannot be read as a supine straight-leg raise.
    return "".join([
        bed(70, 268, 460),
        f'<rect x="92" y="214" width="78" height="28" rx="10" fill="#E2E8F0"/>',  # pillow
        head(128, 196, look="front"),
        f'<ellipse cx="230" cy="214" rx="78" ry="34" fill="{SHIRT}"/>',  # torso on side, chest facing viewer
        f'<text x="230" y="220" text-anchor="middle" font-size="13" font-weight="700" fill="#ECFDF5" font-family="Arial">SIDE</text>',
        limb(168, 214, 150, 248, SKIN),  # bottom arm
        limb(250, 200, 292, 188, SKIN),  # top arm resting
        # bottom leg stays on the mattress
        limb(300, 228, 400, 236, PANTS, 20),
        limb(400, 236, 468, 240, PANTS, 16),
        foot(484, 244, "right"),
        # top leg lifts toward the ceiling, still in the side-lying plane
        limb(300, 206, 400, 150, MOVE, 20),
        limb(400, 150, 468, 118, MOVE, 16),
        foot(484, 112, "right"),
        arrow(430, 168, 470, 100),
        f'<text x="500" y="96" font-size="14" font-weight="700" fill="#0F766E" font-family="Arial">top leg</text>',
        f'<text x="500" y="250" font-size="14" font-weight="700" fill="#234E70" font-family="Arial">bottom leg</text>',
    ])


@scene("h2")
def _():
    # Supine heel slide: one leg stays straight; the other heel slides on the
    # bed toward the buttocks. No resistance band.
    return "".join([
        bed(60, 268, 480),
        f'<rect x="78" y="214" width="70" height="26" rx="10" fill="#E2E8F0"/>',
        head(112, 196, look="front"),
        f'<rect x="150" y="200" width="120" height="52" rx="18" fill="{SHIRT}"/>',
        # straight resting leg
        limb(270, 236, 400, 236, PANTS, 18),
        limb(400, 236, 500, 236, PANTS, 16),
        foot(516, 240, "right"),
        # sliding leg: hip -> bent knee -> heel pulled back toward hip
        limb(270, 220, 360, 188, MOVE, 18),
        limb(360, 188, 300, 246, MOVE, 18),
        f'<ellipse cx="292" cy="250" rx="16" ry="8" fill="{MOVE}"/>',  # heel on the bed
        f'<path d="M470 214 C430 214, 380 230, 310 246" fill="none" stroke="{ARROW}" stroke-width="4"/>',
        f'<polygon points="310,246 322,236 324,252" fill="{ARROW}"/>',
        f'<text x="430" y="198" font-size="14" font-weight="700" fill="#0F766E" font-family="Arial">heel slides in</text>',
        f'<text x="470" y="258" font-size="13" fill="#234E70" font-family="Arial">other leg straight</text>',
    ])


@scene("h3")
def _():
    return "".join([
        counter(400),
        head(280, 88),
        torso(280, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
        limb(266, 190, 262, 278, PANTS, 18),
        limb(294, 190, 370, 210, MOVE, 18),
        foot(262, 288, "front"),
        foot(384, 214, "right"),
        arrow(340, 190, 390, 200),
    ])


@scene("h4")
def _():
    return "".join([
        counter(400),
        stand_side(280, "right"),
        limb(280, 140, 390, 200, SKIN),
        limb(286, 200, 220, 250, MOVE, 18),
        foot(206, 254, "left"),
        arrow(250, 220, 210, 250),
    ])


@scene("h5")
def _():
    return "".join([
        bed(80, 260, 430),
        head(140, 200, look="side"),
        f'<rect x="168" y="210" width="140" height="42" rx="16" fill="{SHIRT}"/>',
        limb(300, 236, 350, 250, PANTS, 16),
        limb(350, 250, 330, 250, PANTS, 14),
        limb(300, 220, 350, 176, MOVE, 16),
        limb(350, 176, 330, 250, MOVE, 14),
        arrow(360, 210, 370, 170),
    ])


@scene("h6")
def _():
    return "".join([
        counter(400),
        head(280, 108),
        torso(280, 130, 50, 70),
        limb(258, 150, 390, 200, SKIN),
        limb(302, 150, 390, 200, SKIN),
        limb(266, 200, 250, 250, PANTS, 18),
        limb(294, 200, 318, 250, PANTS, 18),
        limb(250, 250, 248, 278, PANTS, 16),
        limb(318, 250, 322, 278, PANTS, 16),
        foot(248, 288, "front"),
        foot(322, 288, "front"),
        arrow(280, 180, 280, 220),
    ])


@scene("h7")
def _():
    return "".join([
        counter(400),
        head(300, 88, look="side"),
        torso(300, 112, 46, 78),
        limb(300, 140, 390, 200, SKIN),
        limb(292, 190, 250, 278, PANTS, 18),  # front lunge
        limb(308, 190, 350, 278, MOVE, 18),  # back leg hip flexor
        foot(250, 288, "left"),
        foot(350, 288, "right"),
        arrow(340, 230, 360, 200),
    ])


@scene("h8")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        limb(310, 232, 430, 232, PANTS, 16),
        limb(300, 232, 300, 160, MOVE, 16),
        limb(300, 160, 250, 176, MOVE, 16),
        hand(292, 168),
        arrow(330, 200, 310, 160),
    ])


@scene("h9")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        limb(310, 232, 360, 200, PANTS, 16),
        limb(310, 232, 390, 190, MOVE, 16),  # crossed ankle over knee
        limb(250, 220, 340, 200, SKIN),
        hand(350, 198),
        arrow(390, 180, 360, 200),
    ])


@scene("h10")
def _():
    return "".join([
        head(220, 108),
        torso(220, 130, 50, 70),
        limb(198, 150, 176, 196, SKIN),
        limb(242, 150, 264, 196, SKIN),
        limb(206, 200, 190, 250, PANTS, 16),
        limb(234, 200, 270, 250, MOVE, 16),
        limb(190, 250, 188, 278, PANTS, 16),
        limb(270, 250, 300, 278, MOVE, 16),
        foot(188, 288, "front"),
        foot(300, 288, "right"),
        f'<ellipse cx="230" cy="248" rx="48" ry="10" fill="none" stroke="{BAND}" stroke-width="6"/>',
        arrow(310, 250, 370, 250),
        # second figure stepping
        head(430, 108),
        torso(430, 130, 50, 70),
        limb(416, 200, 400, 278, PANTS, 16),
        limb(444, 200, 470, 278, PANTS, 16),
        foot(400, 288, "front"),
        foot(470, 288, "front"),
        f'<ellipse cx="440" cy="248" rx="48" ry="10" fill="none" stroke="{BAND}" stroke-width="6"/>',
    ])


@scene("h11")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        limb(310, 232, 360, 200, PANTS, 16),
        limb(360, 200, 360, 246, PANTS, 16),
        limb(310, 232, 350, 210, MOVE, 16),
        limb(350, 210, 350, 246, MOVE, 16),
        f'<ellipse cx="355" cy="214" rx="16" ry="22" fill="#FDE68A" stroke="#D97706"/>',  # pillow
        arrow(390, 214, 360, 214),
        arrow(320, 214, 350, 214),
    ])


# ── KNEE ──────────────────────────────────────────────
@scene("k1")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        limb(310, 232, 450, 232, MOVE, 18),
        foot(464, 236, "right"),
        f'<path d="M360 220 q20 -10 40 0" fill="none" stroke="{ARROW}" stroke-width="4"/>',
        arrow(400, 200, 400, 224),
    ])


@scene("k2")
def _():
    return "".join([
        bed(70, 260, 460),
        head(140, 214, look="side"),
        f'<rect x="168" y="214" width="150" height="36" rx="14" fill="{SHIRT}"/>',
        f'<ellipse cx="330" cy="236" rx="28" ry="14" fill="#F8FAFC" stroke="#94A3B8"/>',  # towel roll
        limb(300, 232, 330, 228, PANTS, 16),
        limb(330, 228, 430, 210, MOVE, 16),
        foot(444, 208, "right"),
        arrow(400, 230, 440, 200),
    ])


@scene("k3")
def _():
    return "".join([
        chair(230, 230),
        head(270, 100),
        torso(270, 122, 50, 78),
        limb(292, 200, 292, 250, PANTS, 16),
        limb(270, 200, 360, 200, MOVE, 16),
        foot(374, 200, "right"),
        f'<rect x="368" y="206" width="22" height="12" rx="3" fill="#334155"/>',
        arrow(340, 230, 370, 200),
    ])


@scene("k4")
def _():
    return "".join([
        counter(400),
        stand_side(280, "right"),
        limb(280, 140, 390, 200, SKIN),
        limb(286, 200, 250, 168, MOVE, 18),
        foot(236, 160, "left"),
        arrow(270, 220, 240, 170),
    ])


@scene("k5")
def _():
    return "".join([
        wall(430),
        head(360, 120),
        torso(360, 142, 50, 70),
        limb(338, 168, 318, 210, SKIN),
        limb(382, 168, 400, 210, SKIN),
        limb(346, 212, 320, 250, PANTS, 16),
        limb(374, 212, 400, 250, PANTS, 16),
        limb(320, 250, 318, 278, PANTS, 16),
        limb(400, 250, 402, 278, PANTS, 16),
        foot(318, 288, "front"),
        foot(402, 288, "front"),
        arrow(300, 180, 330, 220),
    ])


@scene("k6")
def _():
    return "".join([
        f'<rect x="300" y="250" width="120" height="28" fill="#94A3B8"/>',
        f'<rect x="418" y="70" width="12" height="208" fill="#64748B"/>',  # railing
        head(250, 100, look="side"),
        torso(256, 122, 46, 70),
        limb(270, 150, 400, 140, SKIN),
        limb(250, 192, 236, 278, PANTS, 18),
        limb(270, 192, 330, 248, MOVE, 18),
        foot(236, 288, "left"),
        foot(342, 250, "right"),
        arrow(300, 230, 340, 230),
    ])


@scene("k7")
def _():
    return "".join([
        counter(400),
        head(280, 78),
        torso(280, 100),
        limb(258, 118, 390, 200, SKIN),
        limb(302, 118, 390, 200, SKIN),
        limb(266, 178, 262, 250, PANTS, 18),
        limb(294, 178, 298, 250, PANTS, 18),
        foot(262, 256, "front"),
        foot(298, 256, "front"),
        arrow(280, 270, 280, 230),
    ])


@scene("k8")
def _():
    return "".join([
        door_anchor(80, 230),
        band_line(108, 230, 270, 236),
        stand_side(300, "right"),
        limb(300, 200, 296, 250, MOVE, 18),
        limb(296, 250, 294, 278, MOVE, 16),
        arrow(330, 230, 310, 210),
    ])


@scene("k9")
def _():
    # Supine straight-leg raise: person is on the BACK, face up. Uninvolved
    # knee is bent with the foot flat; the other leg stays straight and lifts.
    return "".join([
        bed(60, 268, 480),
        f'<rect x="78" y="214" width="70" height="26" rx="10" fill="#E2E8F0"/>',
        head(112, 188, look="front"),
        f'<rect x="150" y="196" width="130" height="56" rx="18" fill="{SHIRT}"/>',
        f'<text x="215" y="228" text-anchor="middle" font-size="13" font-weight="700" fill="#ECFDF5" font-family="Arial">BACK</text>',
        # bent uninvolved leg, foot flat
        limb(280, 236, 340, 200, PANTS, 18),
        limb(340, 200, 340, 250, PANTS, 16),
        foot(352, 254, "right"),
        # straight involved leg lifting
        limb(280, 220, 420, 168, MOVE, 18),
        limb(420, 168, 500, 140, MOVE, 16),
        foot(516, 134, "right"),
        arrow(430, 190, 500, 130),
        f'<text x="360" y="258" font-size="13" fill="#234E70" font-family="Arial">bent knee, foot flat</text>',
    ])


@scene("k10")
def _():
    return "".join([
        bed(70, 250, 460),
        head(150, 214, look="side"),
        f'<rect x="176" y="214" width="170" height="36" rx="14" fill="{SHIRT}"/>',
        limb(340, 232, 420, 232, PANTS, 16),
        limb(340, 232, 300, 180, MOVE, 16),
        f'<path d="M292 176 q-20 20 8 40" fill="none" stroke="#F8FAFC" stroke-width="6"/>',  # towel loop
        hand(250, 200),
        arrow(320, 200, 290, 170),
    ])


@scene("k11")
def _():
    return "".join([
        chair(230, 250),
        f'<rect x="250" y="210" width="160" height="28" rx="12" fill="{PANTS}"/>',
        f'<circle cx="340" cy="224" r="16" fill="{MOVE}"/>',  # patella
        hand(310, 200),
        hand(370, 200),
        arrow(340, 190, 340, 210),
        arrow(340, 258, 340, 238),
        arrow(310, 224, 326, 224),
        arrow(370, 224, 354, 224),
    ])


# ── ANKLE ──────────────────────────────────────────────
@scene("a1")
def _():
    return "".join([
        bed(70, 250, 460),
        head(140, 200, look="side"),
        f'<rect x="168" y="206" width="160" height="36" rx="14" fill="{SHIRT}"/>',
        limb(320, 224, 430, 200, PANTS, 16),
        f'<g transform="rotate(-30 450 196)"><ellipse cx="460" cy="196" rx="18" ry="8" fill="{MOVE}"/></g>',
        f'<g transform="rotate(30 450 196)" opacity="0.45"><ellipse cx="460" cy="196" rx="18" ry="8" fill="{MOVE}"/></g>',
        arrow(490, 170, 490, 220),
    ])


@scene("a2")
def _():
    return "".join([
        chair(230, 230),
        head(270, 100),
        torso(270, 122, 50, 78),
        limb(292, 200, 292, 250, PANTS, 16),
        limb(270, 200, 340, 200, PANTS, 16),
        f'<ellipse cx="360" cy="200" rx="18" ry="8" fill="{MOVE}"/>',
        circle_arrow(360, 200, 26),
    ])


@scene("a3")
def _():
    return "".join([
        chair(200, 220),
        f'<rect x="280" y="290" width="160" height="18" rx="4" fill="#F8FAFC" stroke="#94A3B8"/>',  # towel
        f'<ellipse cx="340" cy="286" rx="22" ry="10" fill="{MOVE}"/>',
        arrow(400, 286, 300, 286),
        head(240, 90),
        torso(240, 112, 50, 78),
        limb(254, 190, 254, 250, PANTS, 16),
        limb(254, 250, 330, 278, MOVE, 16),
    ])


@scene("a4")
def _():
    return "".join([
        wall(470),
        head(260, 88, look="side"),
        torso(270, 112, 46, 78),
        limb(286, 140, 450, 170, SKIN),
        limb(256, 190, 230, 268, PANTS, 18),
        limb(286, 190, 320, 250, MOVE, 18),
        f'<ellipse cx="230" cy="278" rx="16" ry="7" fill="{SHOE}"/>',
        f'<g transform="rotate(-50 330 246)"><ellipse cx="338" cy="246" rx="16" ry="7" fill="{MOVE}"/></g>',
        arrow(360, 250, 400, 250),
    ])


@scene("a5")
def _():
    return "".join([
        wall(470),
        head(260, 70, look="side"),
        torso(270, 94, 46, 78),
        limb(286, 122, 450, 160, SKIN),
        limb(256, 172, 240, 230, PANTS, 18),
        limb(286, 172, 310, 230, MOVE, 18),
        f'<ellipse cx="240" cy="236" rx="10" ry="8" fill="{MOVE}"/>',
        f'<ellipse cx="310" cy="236" rx="10" ry="8" fill="{MOVE}"/>',
        arrow(350, 220, 400, 220),
    ])


@scene("a6")
def _():
    return "".join([
        chair(180, 220),
        f'<circle cx="340" cy="292" r="8" fill="#94A3B8"/>',
        f'<circle cx="370" cy="296" r="8" fill="#64748B"/>',
        f'<circle cx="400" cy="290" r="8" fill="#94A3B8"/>',
        f'<rect x="440" y="268" width="36" height="36" rx="6" fill="#CBD5E1" stroke="#64748B"/>',
        f'<ellipse cx="360" cy="286" rx="20" ry="10" fill="{MOVE}"/>',
        head(220, 90),
        torso(220, 112, 50, 78),
        limb(234, 190, 234, 250, PANTS, 16),
        limb(234, 250, 350, 278, MOVE, 16),
        arrow(370, 280, 440, 276),
    ])


@scene("a7")
def _():
    return "".join([
        wall(430),
        head(340, 100, look="side"),
        torso(330, 122, 46, 70),
        limb(348, 150, 420, 170, SKIN),
        limb(322, 192, 300, 250, PANTS, 18),
        limb(300, 250, 292, 278, PANTS, 16),
        limb(344, 192, 390, 250, MOVE, 18),
        limb(390, 250, 400, 278, MOVE, 16),
        foot(292, 288, "left"),
        foot(400, 288, "right"),
        arrow(360, 180, 400, 170),
    ])


@scene("a8")
def _():
    return "".join([
        bed(70, 250, 460),
        f'<rect x="80" y="80" width="16" height="200" fill="#94A3B8"/>',
        band_line(96, 200, 430, 200),
        head(140, 200, look="side"),
        f'<rect x="168" y="206" width="160" height="36" rx="14" fill="{SHIRT}"/>',
        limb(320, 224, 430, 224, PANTS, 16),
        f'<ellipse cx="456" cy="210" rx="18" ry="8" fill="{MOVE}"/>',
        arrow(470, 200, 470, 170),
    ])


@scene("a9")
def _():
    return "".join([
        counter(400),
        head(280, 78),
        torso(280, 100),
        limb(258, 118, 390, 200, SKIN),
        limb(302, 118, 390, 200, SKIN),
        limb(266, 178, 262, 250, MOVE, 18),
        limb(294, 178, 330, 168, PANTS, 16),  # other foot lifted
        foot(262, 256, "front"),
        arrow(280, 270, 280, 230),
    ])


@scene("a10")
def _():
    return "".join([
        f'<ellipse cx="300" cy="292" rx="70" ry="16" fill="#94A3B8"/>',
        f'<ellipse cx="300" cy="286" rx="54" ry="12" fill="#CBD5E1"/>',
        f'<circle cx="300" cy="300" r="8" fill="#64748B"/>',
        head(300, 88),
        torso(300, 112),
        limb(278, 128, 250, 188, SKIN),
        limb(322, 128, 350, 188, SKIN),
        limb(286, 190, 276, 268, PANTS, 18),
        limb(314, 190, 324, 268, PANTS, 18),
        foot(276, 278, "front"),
        foot(324, 278, "front"),
        arrow(250, 200, 230, 180),
        arrow(350, 200, 370, 180),
    ])


# ── BALANCE ──────────────────────────────────────────────
@scene("b1")
def _():
    return "".join([
        counter(400),
        head(270, 78),
        torso(270, 102, 58, 84),
        limb(246, 122, 390, 196, SKIN, 16),
        limb(294, 122, 390, 196, SKIN, 16),
        hand(400, 200),
        # stance leg planted on the floor
        limb(258, 186, 250, 268, PANTS, 20),
        foot(250, 282, "front"),
        # opposite foot clearly lifted off the floor
        limb(286, 186, 330, 214, MOVE, 18),
        limb(330, 214, 318, 248, MOVE, 16),
        f'<ellipse cx="318" cy="256" rx="14" ry="8" fill="{MOVE}"/>',
        f'<text x="250" y="308" text-anchor="middle" font-size="13" font-weight="700" fill="#234E70" font-family="Arial">standing leg</text>',
        f'<text x="350" y="248" font-size="13" font-weight="700" fill="#C45F16" font-family="Arial">lifted foot</text>',
    ])


@scene("b2")
def _():
    return "".join([
        counter(400),
        head(268, 88),
        torso(276, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
        limb(258, 190, 236, 278, MOVE, 18),
        limb(290, 190, 300, 278, PANTS, 18),
        foot(236, 288, "front"),
        foot(300, 288, "front"),
        arrow(300, 200, 240, 200),
    ])


@scene("b3")
def _():
    return "".join([
        chair(210, 230),
        head(300, 120),
        f'<g transform="rotate(-16 300 170)"><rect x="273" y="142" width="54" height="70" rx="16" fill="{SHIRT}"/></g>',
        limb(278, 160, 250, 200, SKIN),
        limb(322, 160, 350, 200, SKIN),
        limb(286, 210, 270, 250, PANTS, 16),
        limb(314, 210, 334, 250, PANTS, 16),
        limb(270, 250, 268, 278, PANTS, 16),
        limb(334, 250, 338, 278, PANTS, 16),
        foot(268, 288, "front"),
        foot(338, 288, "front"),
        arrow(360, 200, 360, 140),
    ])


@scene("b4")
def _():
    return "".join([
        counter(400),
        head(280, 88),
        torso(280, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
        limb(274, 190, 268, 278, PANTS, 18),
        limb(286, 190, 292, 250, MOVE, 18),
        foot(268, 288, "front"),
        foot(300, 258, "front"),
        arrow(320, 250, 300, 270),
    ])


@scene("b5")
def _():
    return "".join([
        f'<rect x="80" y="300" width="440" height="8" fill="#94A3B8"/>',
        head(300, 88),
        torso(300, 112),
        limb(278, 128, 220, 160, SKIN),
        limb(322, 128, 380, 160, SKIN),
        limb(286, 190, 270, 250, PANTS, 16),
        limb(314, 190, 330, 250, MOVE, 16),
        foot(270, 292, "front"),
        foot(318, 292, "front"),
        arrow(360, 280, 400, 280),
    ])


@scene("b6")
def _():
    return "".join([
        head(220, 88),
        torso(220, 112),
        limb(198, 128, 170, 180, SKIN),
        limb(242, 128, 270, 180, SKIN),
        limb(206, 190, 190, 278, PANTS, 18),
        limb(234, 190, 250, 278, PANTS, 18),
        foot(190, 288, "front"),
        foot(250, 288, "front"),
        head(400, 88),
        torso(400, 112),
        limb(386, 190, 370, 278, MOVE, 18),
        limb(414, 190, 450, 278, MOVE, 18),
        foot(370, 288, "front"),
        foot(450, 288, "front"),
        arrow(280, 200, 350, 200),
    ])


@scene("b7")
def _():
    return "".join([
        counter(400),
        head(280, 88),
        f'<circle cx="280" cy="88" r="22" fill="{SKIN}"/>',
        f'<path d="M268 86 q6 4 12 0 M284 86 q6 4 12 0" stroke="#334155" stroke-width="2" fill="none"/>',
        torso(280, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
        limb(266, 190, 262, 278, PANTS, 18),
        limb(294, 190, 330, 168, MOVE, 18),
        foot(262, 288, "front"),
        foot(342, 168, "right"),
        arrow(340, 200, 350, 150),
    ])


@scene("b8")
def _():
    return "".join([
        counter(400),
        f'<rect x="230" y="278" width="110" height="22" rx="6" fill="#A7F3D0" stroke="#059669"/>',
        stand_front(280),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
    ])


@scene("fb1")
def _():
    return SCENES["b3"]()


@scene("fb2")
def _():
    return "".join([
        counter(400),
        head(280, 88),
        torso(280, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(302, 128, 390, 200, SKIN),
        limb(266, 190, 262, 278, PANTS, 18),
        limb(294, 190, 340, 150, MOVE, 18),
        foot(262, 288, "front"),
        foot(352, 146, "right"),
        arrow(340, 200, 360, 140),
    ])


@scene("fb3")
def _():
    return "".join([
        counter(400),
        head(280, 88),
        torso(280, 112),
        limb(258, 128, 390, 200, SKIN),
        limb(270, 190, 266, 278, PANTS, 18),
        limb(294, 190, 250, 210, MOVE, 16),
        limb(294, 190, 294, 230, MOVE, 16),
        limb(294, 190, 340, 210, MOVE, 16),
        foot(266, 288, "front"),
        f'<circle cx="250" cy="214" r="6" fill="{ARROW}"/>',
        f'<circle cx="294" cy="236" r="6" fill="{ARROW}"/>',
        f'<circle cx="340" cy="214" r="6" fill="{ARROW}"/>',
        f'<text x="236" y="206" font-size="12" fill="#334155" font-family="Arial">12</text>',
        f'<text x="348" y="206" font-size="12" fill="#334155" font-family="Arial">3</text>',
        f'<text x="288" y="254" font-size="12" fill="#334155" font-family="Arial">6</text>',
    ])


@scene("fb4")
def _():
    return "".join([
        f'<rect x="80" y="300" width="440" height="8" fill="#94A3B8"/>',
        head(250, 88, look="side"),
        torso(260, 112, 46, 78),
        limb(276, 140, 250, 190, SKIN),
        limb(260, 190, 230, 278, PANTS, 18),
        limb(276, 190, 310, 250, MOVE, 18),
        foot(230, 288, "left"),
        foot(322, 278, "right"),
        arrow(340, 250, 390, 250),
    ])


@scene("fb5")
def _():
    return "".join([
        f'<rect x="220" y="250" width="90" height="18" fill="#94A3B8"/>',
        f'<rect x="300" y="220" width="90" height="18" fill="#94A3B8"/>',
        f'<rect x="380" y="190" width="90" height="18" fill="#94A3B8"/>',
        f'<rect x="470" y="60" width="12" height="250" fill="#64748B"/>',
        head(280, 100, look="side"),
        torso(286, 122, 46, 70),
        limb(300, 150, 460, 130, SKIN),
        limb(270, 192, 250, 268, PANTS, 18),
        limb(300, 192, 340, 230, MOVE, 18),
        foot(250, 278, "left"),
        foot(352, 228, "right"),
        arrow(360, 200, 400, 170),
    ])


# ── COGNITIVE / ADL ──────────────────────────────────────────────
@scene("c1")
def _():
    cards = [("1 Wash face", 80), ("2 Brush teeth", 220), ("3 Dress", 360)]
    parts = []
    for lab, x in cards:
        parts.append(f'<rect x="{x}" y="90" width="130" height="170" rx="12" fill="#F8FAFC" stroke="#94A3B8" stroke-width="2"/>')
        parts.append(f'<text x="{x+65}" y="190" text-anchor="middle" font-size="14" fill="#0F2744" font-family="Arial">{lab}</text>')
    parts.append(f'<circle cx="145" cy="140" r="22" fill="{SKIN}"/>')
    parts.append(f'<rect x="250" y="120" width="12" height="50" rx="4" fill="#38BDF8"/>')
    parts.append(f'<rect x="400" y="118" width="50" height="40" rx="8" fill="{SHIRT}"/>')
    parts.append(arrow(200, 170, 220, 170))
    parts.append(arrow(340, 170, 360, 170))
    return "".join(parts)


@scene("c2")
def _():
    return "".join([
        f'<rect x="80" y="200" width="440" height="18" rx="4" fill="#94A3B8"/>',
        f'<rect x="100" y="218" width="400" height="90" fill="#CBD5E1"/>',
        f'<rect x="140" y="150" width="70" height="50" rx="6" fill="#F8FAFC" stroke="#64748B"/>',  # recipe
        f'<ellipse cx="280" cy="186" rx="36" ry="16" fill="#E2E8F0" stroke="#64748B"/>',  # pan
        f'<rect x="340" y="160" width="18" height="40" fill="#92400E"/>',
        head(430, 120, look="side"),
        torso(430, 142, 44, 60),
        limb(410, 168, 300, 176, MOVE),
        f'<text x="175" y="178" font-size="12" fill="#334155" font-family="Arial">Recipe</text>',
    ])


@scene("c3")
def _():
    days = ["M", "T", "W", "T", "F", "S", "S"]
    parts = [f'<rect x="90" y="110" width="420" height="150" rx="12" fill="#F8FAFC" stroke="#64748B" stroke-width="2"/>']
    for i, d in enumerate(days):
        x = 110 + i * 56
        parts.append(f'<rect x="{x}" y="140" width="46" height="90" rx="6" fill="#E0F2FE" stroke="#38BDF8"/>')
        parts.append(f'<text x="{x+23}" y="132" text-anchor="middle" font-size="14" fill="#0F2744" font-family="Arial">{d}</text>')
        parts.append(f'<circle cx="{x+23}" cy="170" r="8" fill="{MOVE}"/>')
        parts.append(f'<circle cx="{x+23}" cy="196" r="8" fill="#38BDF8"/>')
    parts.append(f'<text x="300" y="290" text-anchor="middle" font-size="16" fill="#334155" font-family="Arial">Weekly pill organizer + written schedule</text>')
    return "".join(parts)


@scene("c4")
def _():
    return "".join([
        chair(220, 230),
        head(270, 100),
        torso(270, 122, 50, 78),
        limb(292, 150, 330, 200, MOVE),  # dressing affected side first
        f'<rect x="300" y="150" width="70" height="50" rx="8" fill="#93C5FD" opacity="0.9"/>',
        f'<line x1="360" y1="230" x2="400" y2="170" stroke="#92400E" stroke-width="6"/>',  # reacher
        f'<path d="M392 164 h20 v12" stroke="#64748B" stroke-width="4" fill="none"/>',
        f'<text x="300" y="300" text-anchor="middle" font-size="15" fill="#334155" font-family="Arial">Affected side first · reacher · button hook</text>',
    ])


@scene("c5")
def _():
    ps = [("Pace", 80), ("Plan", 210), ("Prioritize", 340), ("Position", 470)]
    parts = []
    for lab, x in ps:
        parts.append(f'<rect x="{x}" y="110" width="110" height="140" rx="14" fill="#F8FAFC" stroke="#0F9D8A" stroke-width="3"/>')
        parts.append(f'<text x="{x+55}" y="185" text-anchor="middle" font-size="16" font-weight="700" fill="#0F766E" font-family="Arial">{lab}</text>')
    return "".join(parts)


@scene("c6")
def _():
    parts = []
    labels = [("Reach shelf", 70), ("Carry bag", 200), ("Open jar", 330), ("Button shirt", 460)]
    for lab, x in labels:
        parts.append(f'<rect x="{x}" y="100" width="110" height="170" rx="12" fill="#F8FAFC" stroke="#CBD5E1"/>')
        parts.append(f'<text x="{x+55}" y="250" text-anchor="middle" font-size="13" fill="#0F2744" font-family="Arial">{lab}</text>')
    parts.append(f'<rect x="100" y="120" width="50" height="10" fill="#94A3B8"/>')
    parts.append(limb(115, 170, 125, 128, MOVE, 10))
    parts.append(f'<rect x="230" y="150" width="40" height="46" rx="6" fill="#F59E0B"/>')
    parts.append(f'<circle cx="385" cy="160" r="22" fill="#E2E8F0" stroke="#64748B"/>')
    parts.append(f'<rect x="500" y="140" width="36" height="50" rx="6" fill="#93C5FD"/>')
    return "".join(parts)


@scene("c7")
def _():
    return "".join([
        bed(50, 240, 200),
        chair(360, 230),
        # log roll to sit
        head(120, 200, look="side"),
        f'<rect x="140" y="206" width="90" height="32" rx="12" fill="{SHIRT}"/>',
        head(250, 150, look="side"),
        torso(250, 172, 44, 60),
        limb(264, 232, 300, 278, PANTS, 14),
        # stand transfer
        head(430, 110),
        torso(430, 132, 44, 64),
        limb(416, 196, 410, 278, PANTS, 14),
        limb(444, 196, 450, 278, PANTS, 14),
        f'<rect x="300" y="200" width="50" height="10" rx="4" fill="#F59E0B"/>',  # gait belt
        arrow(200, 180, 240, 160),
        arrow(320, 180, 400, 150),
    ])


@scene("c8")
def _():
    return "".join([
        f'<rect x="70" y="80" width="200" height="200" rx="8" fill="#F8FAFC" stroke="#94A3B8"/>',
        f'<rect x="90" y="200" width="70" height="50" fill="#FECACA"/>',  # rug hazard
        f'<text x="125" y="230" text-anchor="middle" font-size="11" fill="#7F1D1D" font-family="Arial">Loose rug</text>',
        f'<rect x="180" y="110" width="60" height="40" fill="#FDE68A"/>',
        f'<text x="210" y="134" text-anchor="middle" font-size="11" fill="#334155" font-family="Arial">Light</text>',
        f'<rect x="310" y="80" width="220" height="200" rx="8" fill="#F8FAFC" stroke="#94A3B8"/>',
        f'<rect x="340" y="140" width="18" height="90" fill="#64748B"/>',  # grab bar
        f'<rect x="330" y="140" width="80" height="12" fill="#64748B"/>',
        f'<text x="420" y="250" text-anchor="middle" font-size="13" fill="#334155" font-family="Arial">Grab bar</text>',
        f'<text x="170" y="300" font-size="14" fill="#334155" font-family="Arial">Walk-through: rugs, lighting, clutter, bathroom</text>',
    ])


# ── BREATHING ──────────────────────────────────────────────
@scene("br1")
def _():
    return "".join([
        chair(250, 240),
        head(300, 100),
        torso(300, 122, 56, 86),
        limb(276, 150, 250, 176, SKIN),
        hand(292, 168),  # hand on chest
        limb(324, 160, 318, 200, MOVE),
        hand(314, 208, MOVE),  # hand on belly
        f'<ellipse cx="300" cy="200" rx="16" ry="12" fill="{MOVE}" opacity="0.5"/>',
        arrow(350, 200, 350, 170),
        f'<text x="360" y="168" font-size="13" fill="#334155" font-family="Arial">belly rises</text>',
    ])


@scene("br2")
def _():
    return "".join([
        head(300, 140, r=48),
        f'<ellipse cx="300" cy="168" rx="10" ry="6" fill="#BE123C"/>',  # pursed lips
        f'<path d="M318 168 q30 -6 50 0" fill="none" stroke="{ARROW}" stroke-width="3"/>',
        f'<text x="300" y="250" text-anchor="middle" font-size="16" fill="#334155" font-family="Arial">Inhale nose 2s · exhale pursed lips 4s</text>',
    ])


@scene("br3")
def _():
    return "".join([
        head(220, 110, look="side"),
        torso(230, 132, 50, 78),
        limb(250, 160, 310, 176, SKIN),
        f'<rect x="318" y="120" width="46" height="110" rx="8" fill="#E0F2FE" stroke="#0284C7" stroke-width="3"/>',
        f'<rect x="332" y="150" width="18" height="50" rx="4" fill="#38BDF8"/>',  # piston
        f'<circle cx="341" cy="146" r="10" fill="#F8FAFC" stroke="#0284C7"/>',
        limb(250, 176, 318, 176, SKIN),
        f'<path d="M250 150 q20 8 40 10" fill="none" stroke="#334155" stroke-width="3"/>',
        arrow(380, 190, 380, 130),
        limb(214, 210, 204, 278, PANTS, 16),
        limb(246, 210, 256, 278, PANTS, 16),
    ])


@scene("br4")
def _():
    labels = [("1 Control", 80), ("2 Expand", 220), ("3 Huff", 360)]
    parts = []
    for i, (lab, x) in enumerate(labels):
        parts.append(f'<rect x="{x}" y="100" width="130" height="170" rx="12" fill="#F8FAFC" stroke="#0F9D8A" stroke-width="2"/>')
        parts.append(head(x + 65, 150, 18))
        parts.append(torso(x + 65, 172, 40, 50))
        parts.append(f'<text x="{x+65}" y="250" text-anchor="middle" font-size="14" fill="#0F2744" font-family="Arial">{lab}</text>')
    parts.append(arrow(200, 180, 220, 180))
    parts.append(arrow(340, 180, 360, 180))
    return "".join(parts)


@scene("br5")
def _():
    return "".join([
        head(280, 120, look="side", r=28),
        f'<ellipse cx="312" cy="128" rx="12" ry="8" fill="#BE123C"/>',
        f'<path d="M328 120 q40 -16 70 -8" fill="none" stroke="{ARROW}" stroke-width="4"/>',
        f'<text x="400" y="110" font-size="18" fill="#0F766E" font-family="Arial">huff</text>',
        torso(270, 156, 54, 80),
        f'<ellipse cx="300" cy="230" rx="28" ry="16" fill="#FDE68A"/>',  # pillow if needed
        limb(256, 236, 246, 290, PANTS, 16),
        limb(286, 236, 296, 290, PANTS, 16),
    ])


@scene("br6")
def _():
    steps = [("In 4", 80), ("Hold 4", 210), ("Out 4", 340), ("Hold 4", 470)]
    parts = [f'<rect x="250" y="70" width="100" height="100" fill="none" stroke="#0F9D8A" stroke-width="8"/>']
    for lab, x in steps:
        parts.append(f'<rect x="{x}" y="210" width="100" height="70" rx="10" fill="#F8FAFC" stroke="#CBD5E1"/>')
        parts.append(f'<text x="{x+50}" y="252" text-anchor="middle" font-size="16" fill="#0F2744" font-family="Arial">{lab}</text>')
    return "".join(parts)


@scene("br7")
def _():
    return "".join([
        chair(250, 240),
        head(300, 100),
        torso(300, 122, 56, 86),
        limb(324, 150, 350, 176, MOVE),
        hand(356, 180, MOVE),  # hand on side ribs
        f'<ellipse cx="332" cy="176" rx="14" ry="18" fill="{MOVE}" opacity="0.45"/>',
        arrow(380, 176, 410, 176),
        f'<text x="300" y="300" text-anchor="middle" font-size="15" fill="#334155" font-family="Arial">Breathe into the hand on the rib segment</text>',
    ])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    import json
    exercises = json.loads(Path("/tmp/exercises.json").read_text())
    missing = []
    for ex in exercises:
        eid = ex["id"]
        fn = SCENES.get(eid)
        if not fn:
            missing.append(eid)
            continue
        name = ex["name"].encode("utf-8").decode("unicode_escape") if "\\u" in ex["name"] else ex["name"]
        (OUT / f"{eid}.svg").write_text(svg_wrap(name, fn(), POSITIONS.get(eid, "")))
    print("wrote", len(list(OUT.glob("*.svg"))), "missing", missing)


if __name__ == "__main__":
    main()
