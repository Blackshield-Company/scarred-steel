#!/usr/bin/env python3
"""Source-level checks for the equipped-weapon swing guard.

The test evaluates the real SwingUsesWeapon return expression and checks call
order in the real Papyrus sources. It does not run Skyrim or verify in-game
behavior. Papyrus string equality ignores case, so the Python model only
covers the exact event names.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WEAR_PATH = ROOT / "src/papyrus/SCS_WearScript.psc"
ALIAS_PATH = ROOT / "src/papyrus/SCS_PlayerAliasScript.psc"

TRUTH_TABLE = [
    ("weaponSwing", False, False, False),
    ("weaponLeftSwing", False, False, False),
    ("arrowRelease", False, False, False),
    ("weaponSwing", True, False, True),
    ("arrowRelease", True, False, True),
    ("weaponLeftSwing", True, False, False),
    ("weaponLeftSwing", False, True, True),
    ("weaponSwing", False, True, False),
    ("arrowRelease", False, True, False),
    ("weaponSwing", True, True, True),
    ("weaponLeftSwing", True, True, True),
    ("arrowRelease", True, True, True),
    ("", True, True, False),
    ("bashStop", True, True, False),
]


class CheckFailure(Exception):
    pass


def require(condition, message):
    if not condition:
        raise CheckFailure(message)


def extract_swing_expression(source):
    pattern = re.compile(
        r"^Bool Function SwingUsesWeapon\(String asEventName, Bool abRightArmed, Bool abLeftArmed\)\n"
        r"(?P<body>.*?)"
        r"^EndFunction\s*$",
        re.MULTILINE | re.DOTALL,
    )
    matches = list(pattern.finditer(source))
    require(len(matches) == 1, "expected exactly one SwingUsesWeapon function")
    body_lines = [
        line.strip()
        for line in matches[0].group("body").splitlines()
        if line.strip()
    ]
    require(
        len(body_lines) == 1,
        "SwingUsesWeapon body must contain exactly one nonblank line",
    )
    returned = re.fullmatch(r"Return\s+(.+)", body_lines[0])
    require(returned is not None, "SwingUsesWeapon body must be one Return expression")
    return returned.group(1)


def extract_event(source, name):
    pattern = re.compile(
        rf"^Event {re.escape(name)}\([^\n]*\)\n(?P<body>.*?)^EndEvent\s*$",
        re.MULTILINE | re.DOTALL,
    )
    matches = list(pattern.finditer(source))
    require(len(matches) == 1, f"expected exactly one {name} event")
    return matches[0].group("body")


def evaluate(expression, event_name, right_armed, left_armed):
    python_expression = (
        expression.replace("&&", " and ")
        .replace("||", " or ")
        .replace("!", " not ")
    )
    return eval(
        python_expression,
        {"__builtins__": {}},
        {
            "asEventName": event_name,
            "abRightArmed": right_armed,
            "abLeftArmed": left_armed,
        },
    )


def check_source_wiring(wear_source, alias_source):
    animation = extract_event(alias_source, "OnAnimationEvent")
    guard = animation.find("Wear.SwingUsesWeapon(asEventName, abRightArmed, abLeftArmed)")
    add_wear = animation.find("Wear.AddWeaponWear(1)")
    require(guard >= 0, "OnAnimationEvent does not call Wear.SwingUsesWeapon")
    require(add_wear >= 0, "OnAnimationEvent does not call Wear.AddWeaponWear(1)")
    require(guard < add_wear, "SwingUsesWeapon must be called before AddWeaponWear(1)")
    require(
        "player.GetEquippedWeapon(False) != None" in animation,
        "right-hand armedness must come from GetEquippedWeapon(False)",
    )
    require(
        "player.GetEquippedWeapon(True) != None" in animation,
        "left-hand armedness must come from GetEquippedWeapon(True)",
    )

    on_hit = extract_event(alias_source, "OnHit")
    require(
        "Wear.PlayerWearingBodyArmor()" in on_hit,
        "OnHit no longer calls Wear.PlayerWearingBodyArmor()",
    )
    require("Wear.AddArmorWear" in on_hit, "OnHit no longer calls Wear.AddArmorWear")
    require(
        re.search(r"^Function AddWeaponWear\(Int amount\)\s*$", wear_source, re.MULTILINE)
        is not None,
        "SCS_WearScript no longer defines AddWeaponWear",
    )
    require(
        re.search(
            r"^Bool Function PlayerWearingBodyArmor\(\)\s*$",
            wear_source,
            re.MULTILINE,
        )
        is not None,
        "SCS_WearScript no longer defines PlayerWearingBodyArmor",
    )


def main():
    try:
        wear_source = WEAR_PATH.read_text(encoding="utf-8")
        alias_source = ALIAS_PATH.read_text(encoding="utf-8")
        expression = extract_swing_expression(wear_source)
        for event_name, right_armed, left_armed, expected in TRUTH_TABLE:
            actual = evaluate(expression, event_name, right_armed, left_armed)
            require(
                type(actual) is bool and actual == expected,
                f"{event_name!r}, right={right_armed}, left={left_armed}: "
                f"expected {expected}, got {actual!r}",
            )
        print(f"PASS: {len(TRUTH_TABLE)} SwingUsesWeapon truth-table cases")
        check_source_wiring(wear_source, alias_source)
        print("PASS: swing guard call order, armedness inputs, and armor wear wiring")
    except Exception as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 1
    print("All source-level checks passed; the running game was not tested.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
