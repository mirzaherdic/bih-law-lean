"""Reads the rows of a price list of health services in Narodne novine Županije Posavske by position (MH-3397).

A row prints its code, points, price and participation on one line. A name of several lines is centred on that line (the
middle of four lines may stand half a line lower), and the gap to the next
name is wider than the line pitch.
Called by zp_health_insurance_bylaws.py.
"""
import re
import statistics

CODE = re.compile(r"^(\d+|SET\d)(?: (.*))?$")
NUMBER = r"\d[\d.]*(?:,\d+)?"
CELLS = re.compile(rf"^(?:(.*) )??({NUMBER}) ({NUMBER}) ({NUMBER})$")


def joined(parts: list[str]) -> str:
    text = ""
    for part in parts:
        text += part if not text or text.endswith("-") else " " + part
    return text


def offset(run: list, anchor: dict) -> float:
    off = (run[0][0] + run[-1][0]) / 2 - anchor["y"]
    return min(off, off + 5.5, off - 5.5, key=abs) if len(run) in (4, 6) else off


def rows(lines: list[tuple[float, float, str]], code_x: float, number_x: float,
         sizes: list[int] | None = None) -> list[list[str]]:
    """[code, name, number, ...] per row of a page; lines are (height, left edge, text) from the top down. sizes: the lines of
    each name, read by eye, for a page whose names stand too close to be told apart."""
    anchors: list[dict] = []
    names: list[tuple[float, str, int | None]] = []
    cells: list[tuple[float, str]] = []
    inline: set[int] = set()         # names printed on the code's line: each opens its row
    for y, x, text in lines:
        code = CODE.match(text) if x < code_x else None
        own = None
        if code:
            own = len(anchors)
            anchors.append({"code": code[1], "y": y, "cells": []})
            text = code[2] or ""
        found = CELLS.match(text)
        if found and (found[1] or x >= number_x or code):
            cells.append((y, " ".join(found.groups()[1:])))
            text = found[1] or ""
        elif x >= number_x:
            cells.append((y, text))
            text = ""
        if text and not code and x < code_x:      # the last word of a name, printed under the code
            own = len(anchors) - 1
            y = names[-1][0] - 11.0
        if text:
            if code:
                inline.add(len(names))
            names.append((y, text, own))
    for y, text in cells:
        near = min(anchors, key=lambda a: abs(a["y"] - y))
        if abs(near["y"] - y) > 4:
            raise SystemExit(f"numbers without a code: {text}")
        near["cells"] += text.split()
    gaps = [a[0] - b[0] for a, b in zip(names, names[1:]) if a[0] - b[0] > 9]
    pitch = statistics.median([g for g in gaps if g < min(gaps) + 2]) if gaps else 0
    # split the name lines into one run per code so that each run is centred on its code line
    best: dict[int, tuple[float, list[int]]] = {0: (0.0, [0])}
    for k, anchor in enumerate(anchors):
        step: dict[int, tuple[float, list[int]]] = {}
        for start, (cost, cuts) in best.items():
            for end in [start + sizes[k]] if sizes else range(start + 1, min(start + 9, len(names) + 1)):
                run = names[start:end]
                if any(own not in (None, k) for _, _, own in run) or not inline.isdisjoint(range(start + 1, end)):
                    break
                if any(own == k for _, _, own in names[end:end + 9]):
                    continue
                off = offset(run, anchor)
                gap = names[end - 1][0] - names[end][0] if end < len(names) else 99.0
                total = cost + off * off + max(0.0, 20 - 20 * max(0.0, gap - pitch))
                if end not in step or total < step[end][0]:
                    step[end] = (total, cuts + [end])
        best = step
    if len(names) not in best:
        raise SystemExit(f"names and codes do not match: {[a['code'] for a in anchors]}")
    _, cuts = best[len(names)]
    out, doubtful = [], []
    for anchor, start, end in zip(anchors, cuts, cuts[1:]):
        out.append([anchor["code"], joined([n[1] for n in names[start:end]]), *anchor["cells"]])
        if abs(off := offset(names[start:end], anchor)) > 3 and not sizes:
            doubtful.append(f"{anchor['code']} ({off:.1f})")
    if doubtful:
        print("names off their code line:", ", ".join(doubtful))
    return out
