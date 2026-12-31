
#!/usr/bin/env python3

import json
import subprocess


def run_playerctl(*args):
    try:
        result = subprocess.run(
            ["playerctl", *args],
            capture_output=True,
            text=True,
            timeout=2
        )

        if result.returncode == 0:
            return result.stdout.strip()

    except (subprocess.TimeoutExpired, FileNotFoundError):
        pass

    return None


def main():
    players = run_playerctl("-l")

    if not players:
        print(json.dumps({
            "text": "",
            "class": "hidden",
            "tooltip": ""
        }))
        return

    active_players = []

    for player in players.splitlines():
        status = run_playerctl("-p", player, "status")

        if status in ("Playing", "Paused"):
            active_players.append((player, status))

    active_players.sort(
        key=lambda item: item[1] != "Playing"
    )

    if not active_players:
        print(json.dumps({
            "text": "",
            "class": "hidden",
            "tooltip": ""
        }))
        return

    player, status = active_players[0]

    artist = run_playerctl(
        "-p", player, "metadata", "artist"
    ) or ""

    title = run_playerctl(
        "-p", player, "metadata", "title"
    ) or ""

    # Fallback to browser-provided track metadata
    if not title:
        title = run_playerctl(
            "-p", player, "metadata",
            "--format", "{{xesam:title}}"
        ) or ""

    if not artist:
        artist = run_playerctl(
            "-p", player, "metadata",
            "--format", "{{xesam:artist}}"
        ) or ""

    if not title:
        title = player

    metadata = f"{artist} - {title}" if artist else title

    if status == "Playing":
        prefix = "♪"
        css_class = "playing"
    else:
        prefix = "⏸"
        css_class = "paused"

    print(json.dumps({
        "text": f"{prefix} {metadata}"[:40],
        "tooltip": (
            f"Player: {player}\n"
            f"Status: {status}\n"
            f"{metadata}"
        ),
        "class": css_class
    }, ensure_ascii=False))


if __name__ == "__main__":
    main()
