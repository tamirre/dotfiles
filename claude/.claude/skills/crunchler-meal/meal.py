#!/usr/bin/env python3
"""Finds foods in Crunchler's lists and writes meals that it can import. See SKILL.md."""
import argparse, datetime, os, re, secrets, sys, time
from pathlib import Path

HEAD = "crunchler 1"
MEALS = ["breakfast", "lunch", "dinner", "snacks"]
MAX_ITEMS = 24                   # MEAL_ITEMS_MAX in the app


def foods():
    """id -> (German, English, [kcal, protein, carbs, fat, fibre] as texts)"""
    assets = Path(os.environ.get("CRUNCHLER_DIR", Path.home() / "crunchler")) / "assets"
    out = {}
    try:
        for line in open(assets / "foods.tsv", encoding="utf-8"):
            f = line.rstrip("\n").split("\t")
            out[f[0]] = (f[1], f[2], f[3:8])
        for line in open(assets / "products.tsv", encoding="utf-8"):
            f = line.rstrip("\n").split("\t")
            out["=" + f[0]] = (f[1], f[1], f[2:7])
    except FileNotFoundError as e:
        sys.exit(f"No food list: {e.filename}. Set CRUNCHLER_DIR to the crunchler repo.")
    return out


def find(args):
    all_foods = foods()
    for pattern in args.patterns:
        want = re.compile(pattern, re.I)
        hits = [(i, f) for i, f in all_foods.items() if want.search(f[0]) or want.search(f[1])]
        print(f"== {pattern}: {len(hits)}" + (f", the first {args.max}" if len(hits) > args.max else ""))
        for i, (de, en, m) in hits[:args.max]:
            print(f"{i:15} {m[0]:>5} kcal  P {m[1]:>5}  C {m[2]:>5}  F {m[3]:>5}  fibre {m[4]:>5}  {de}" + (f" / {en}" if en != de else ""))


def item(text, all_foods):
    food, _, grams = text.rpartition("=")
    try:
        grams = float(grams)
    except ValueError:
        grams = 0
    if not food or not 0 < grams <= 100000:
        sys.exit(f"Not food=grams: {text}")
    if "|" in food:
        name, *m = food.split("|")
        name = " ".join(name.split())
        if len(m) != 5 or not name or not all(re.fullmatch(r"-|\d+(\.\d+)?", v) for v in m):
            sys.exit(f"Not name|kcal|protein|carbs|fat|fibre=grams: {text}")
        return "~" + secrets.token_hex(8), grams, name, name, m
    if food not in all_foods:
        sys.exit(f"Not in the lists: {food}")
    de, en, m = all_foods[food]
    return food, grams, de, en, m


def make(args):
    all_foods = foods()
    items = [item(t, all_foods) for t in args.items]
    if len(items) > MAX_ITEMS:
        sys.exit(f"At most {MAX_ITEMS} foods in a meal")
    if bool(args.day) != bool(args.meal):
        sys.exit("--day and --meal go together")
    if args.id and (args.day or not re.fullmatch(r"~[0-9a-z]{1,18}", args.id)):
        sys.exit("--id is the ~id of a saved meal, without --day")

    total, unknown = [0.0] * 5, False
    for _, grams, de, _, m in items:
        v = [0 if x == "-" else float(x) * grams / 100 for x in m]
        unknown |= "-" in m[:4]
        total = [a + b for a, b in zip(total, v)]
        print(f"{grams:6g} g {v[0]:5.0f} kcal  P {v[1]:5.1f}  C {v[2]:5.1f}  F {v[3]:5.1f}  {de}")
    print("  total  {:5.0f} kcal  P {:5.1f}  C {:5.1f}  F {:5.1f}  fibre {:.1f}".format(*total))
    if unknown:
        print("Some values aren't known, so the total is too low")

    now = str(int(time.time() * 1000))
    if args.day:
        day = datetime.date.fromisoformat(args.day).isoformat()
        lines = ["\t".join(["entry", "~" + secrets.token_hex(8), now, "0", day, str(MEALS.index(args.meal)), i, f"{g:.2f}", *m, de, en])
                 for i, g, de, en, m in items]
    else:
        fields = ["meal", args.id or "~" + secrets.token_hex(8), now, "0", " ".join(args.name.split())]
        for i, g, de, en, m in items:
            fields += [i, f"{g:.2f}", *m, de, en]
        lines = ["\t".join(fields)]
        print("id", fields[1])
    out = Path(args.out)
    old = out.read_text(encoding="utf-8").splitlines()[1:] if args.add and out.exists() else []
    new_ids = {l.split("\t")[1] for l in lines}
    old = [l for l in old if l.split("\t")[1] not in new_ids]
    out.write_text("\n".join([HEAD, *old, *lines]) + "\n", encoding="utf-8")
    print("written to", out)


p = argparse.ArgumentParser(description=__doc__)
sub = p.add_subparsers(required=True)
f = sub.add_parser("find", help="foods whose name matches")
f.add_argument("patterns", nargs="+")
f.add_argument("--max", type=int, default=25)
f.set_defaults(run=find)
m = sub.add_parser("make", help="a meal from food=grams ...")
m.add_argument("name")
m.add_argument("items", nargs="+")
m.add_argument("--day")
m.add_argument("--meal", choices=MEALS)
m.add_argument("--id")
m.add_argument("--add", action="store_true", help="keep what's in the file")
m.add_argument("--out", required=True)
m.set_defaults(run=make)
args = p.parse_args()
args.run(args)
