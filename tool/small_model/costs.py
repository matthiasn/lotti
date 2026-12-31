#!/usr/bin/env python3
"""What each step cost in money, GPU time and Claude usage, and the price per point gained.

python3 -m tool.small_model.costs add LOG --step NAME [--usd X] [--gpu-hours H [--rented]]
                                      [--claude-session FILE --since TIME] [--claude-usd X]
python3 -m tool.small_model.costs show LOG
python3 -m tool.small_model.costs price LOG --steps A,B --before RESULT.json --after RESULT.json

--usd-per-hour gives the hours of an own machine the price of a rented one, so
that they do not look free; the money paid is shown beside it.
One point is one more note in 100 that needs no correction.
"""

import argparse
import sys
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import read_json
from tool.lotti_gym_billing import decimal_amount
from tool.small_model.notes import append_lines, read_lines
from tool.small_model.score import compare

CLAUDE_KINDS = ("input", "cacheRead", "output")


def amount(value):
    """An exact amount that is known and not negative."""
    exact = decimal_amount(value)
    if exact is None:
        raise ValueError(f"Not an amount: {value}")
    return exact


def log_cost(path, step, *, usd=0, gpu_hours=0, rented=False, claude_tokens=None, claude_usd=None, note=""):
    append_lines(path, [{
        "at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "step": step,
        "paidUsd": str(amount(usd)),
        "gpuHours": str(amount(gpu_hours)),
        "rented": rented,
        "claudeTokens": claude_tokens or dict.fromkeys(CLAUDE_KINDS, 0),
        # The subscription has no price per token; None says "not valued".
        "claudeUsd": None if claude_usd is None else str(amount(claude_usd)),
        "note": note,
    }])


def claude_usage(session, since):
    """Tokens a Claude Code session file reports from a moment on; its text is not kept."""
    start, usage = datetime.fromisoformat(since), {}
    if start.tzinfo is None:
        raise ValueError("--since needs a time zone, for example 2027-01-05T09:00:00+01:00")
    for row in read_lines(session):
        if row.get("type") == "assistant" and datetime.fromisoformat(row["timestamp"].replace("Z", "+00:00")) >= start:
            # One message is written once per content block, each time with its usage.
            usage[row["message"]["id"]] = row["message"].get("usage") or {}
    return {
        "input": sum(u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0) for u in usage.values()),
        "cacheRead": sum(u.get("cache_read_input_tokens", 0) for u in usage.values()),
        "output": sum(u.get("output_tokens", 0) for u in usage.values()),
    }


def totals(rows, steps=None, usd_per_hour=0):
    """Sum per step: paid, GPU hours, value (paid plus own hours at `usd_per_hour`) and Claude."""
    result = {}
    for row in rows:
        if steps is not None and row["step"] not in steps:
            continue
        step = result.setdefault(row["step"], {
            "paid": Decimal(0), "gpuHours": Decimal(0), "value": Decimal(0),
            "claudeUsd": Decimal(0), "claudeOpen": False, "claudeTokens": dict.fromkeys(CLAUDE_KINDS, 0),
        })
        paid, hours = amount(row["paidUsd"]), amount(row["gpuHours"])
        step["paid"] += paid
        step["gpuHours"] += hours
        # Rented hours are in the money paid already.
        step["value"] += paid + (0 if row["rented"] else hours * amount(usd_per_hour))
        step["claudeUsd"] += amount(row["claudeUsd"] or 0)
        step["claudeOpen"] |= row["claudeUsd"] is None and any(row["claudeTokens"].values())
        for kind in CLAUDE_KINDS:
            step["claudeTokens"][kind] += row["claudeTokens"][kind]
    missing = set(steps or ()) - set(result)
    if missing:
        raise ValueError(f"Not in the cost log: {', '.join(sorted(missing))}")
    return result


def price_per_point(usd, points):
    """None when nothing was gained: a loss has no price."""
    return float(usd) / points if points > 0 else None


def _usd(value):
    return "no gain, no price" if value is None else f"${value:.2f}"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    add = commands.add_parser("add")
    add.add_argument("--step", required=True)
    add.add_argument("--usd", default=0)
    add.add_argument("--gpu-hours", default=0)
    add.add_argument("--rented", action="store_true", help="the hours are part of --usd")
    add.add_argument("--claude-session", type=Path)
    add.add_argument("--since", help="count the session from this ISO time on")
    add.add_argument("--claude-usd", help="what the Claude work would cost at list price")
    add.add_argument("--note", default="")
    show = commands.add_parser("show")
    price = commands.add_parser("price")
    price.add_argument("--steps", required=True, help="the steps that led from one result to the other")
    price.add_argument("--before", type=Path, required=True)
    price.add_argument("--after", type=Path, required=True)
    for command in (show, price):
        command.add_argument("--usd-per-hour", default=0, help="price of an hour on an own machine")
    for command in (add, show, price):
        command.add_argument("log", type=Path)
    args = parser.parse_args(argv)
    if args.command == "add":
        if bool(args.claude_session) != bool(args.since):
            raise ValueError("--claude-session and --since go together")
        tokens = claude_usage(args.claude_session, args.since) if args.claude_session else None
        log_cost(args.log, args.step, usd=args.usd, gpu_hours=args.gpu_hours, rented=args.rented,
                 claude_tokens=tokens, claude_usd=args.claude_usd, note=args.note)
        return 0
    rows = read_lines(args.log)
    if args.command == "show":
        print(f"{'step':24}{'paid':>10}{'GPU hours':>11}{'with hours':>11}{'Claude $':>12}  Claude tokens in / cached / out")
        steps = totals(rows, usd_per_hour=args.usd_per_hour)
        for name, step in steps.items():
            tokens = " / ".join(f"{step['claudeTokens'][kind]:,}" for kind in CLAUDE_KINDS)
            claude = "not valued" if step["claudeOpen"] else f"{step['claudeUsd']:.2f}"
            print(f"{name:24}{step['paid']:>10.2f}{step['gpuHours']:>11.2f}{step['value']:>11.2f}{claude:>12}  {tokens}")
        paid, value = (sum(s[key] for s in steps.values()) for key in ("paid", "value"))
        print(f"{'total':24}{paid:>10.2f}{'':11}{value:>11.2f}")
        return 0
    steps = list(totals(rows, args.steps.split(","), args.usd_per_hour).values())
    paid, value, claude = (sum(s[key] for s in steps) for key in ("paid", "value", "claudeUsd"))
    gain = compare(read_json(args.before), read_json(args.after))["all", "note"]
    print(f"gained {gain['points']:+.1f} points (95% range {gain['low']:+.1f} to {gain['high']:+.1f})")
    if gain["low"] <= 0:
        print("The range includes zero: this gain may be luck.")
    print(f"per point, own hours included: {_usd(price_per_point(value, gain['points']))}")
    print(f"per point, money paid:         {_usd(price_per_point(paid, gain['points']))}")
    with_claude = "not valued" if any(s["claudeOpen"] for s in steps) else _usd(price_per_point(value + claude, gain["points"]))
    print(f"per point, with Claude's work: {with_claude}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
