import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

LEVEL_TARGETS = {
    "assets/data/words_a1.json": 500,
    "assets/data/words_a2.json": 600,
    "assets/data/words_b1.json": 900,
    "assets/data/words_b2.json": 1000,
}

REQUIRED_CATEGORIES = [
    "airport_travel",
    "restaurants_cafes",
    "birthdays_celebrations",
    "living_room_home",
    "bedroom_daily_routine",
    "bathroom_personal_care",
    "shopping_bargaining",
    "socializing_small_talk",
    "emergencies_pharmacy",
    "work_university",
]

EXPECTED_PRONOUNS = [
    "yo",
    "tú",
    "él/ella/ud.",
    "nosotros",
    "vosotros",
    "ellos/ellas/uds.",
]

EXPECTED_TENSES = ["present", "preterite", "imperfect", "future"]

ARABIC_RE = re.compile(r"[\u0600-\u06FF]")
DUMMY_RE = re.compile(
    r"\b(word_\d+|placeholder|dummy|sample_word|lorem ipsum)\b",
    re.IGNORECASE,
)
MARKER_RE = re.compile(r"\b(TODO|FIXME|TBD)\b")


def main():
    errors = []
    global_spanish = set()
    global_ids = set()
    level_counts = {}

    for rel_path, target in LEVEL_TARGETS.items():
        full_path = os.path.join(ROOT, rel_path)
        if not os.path.exists(full_path):
            errors.append(f"Missing required dataset file: {rel_path}")
            continue
        with open(full_path, "r", encoding="utf-8") as f:
            data = json.load(f)
        if not isinstance(data, list):
            errors.append(f"{rel_path} must be a JSON array")
            continue

        level_counts[rel_path] = len(data)
        if len(data) < target:
            errors.append(f"{rel_path} has {len(data)} entries; expected >= {target}")

        for idx, item in enumerate(data):
            wid = str(item.get("id", "")).strip()
            sp = str(item.get("spanish", "")).strip()
            en = str(item.get("english", "")).strip()
            ar = str(item.get("arabic", "")).strip()
            pos = str(item.get("pos", "")).strip()
            ex_es = str(item.get("example_es", "")).strip()
            ex_en = str(item.get("example_en", "")).strip()
            ex_ar = str(item.get("example_ar", "")).strip()

            if not wid or wid in global_ids:
                errors.append(f"{rel_path}[{idx}] duplicate or empty id '{wid}'")
            global_ids.add(wid)

            if not sp or not en or not ar:
                errors.append(f"{rel_path}[{idx}] ({wid}) empty core fields")
            if not ARABIC_RE.search(ar) or not ARABIC_RE.search(ex_ar):
                errors.append(f"{rel_path}[{idx}] ({sp}) missing Arabic script")
            if not ex_es or not ex_en:
                errors.append(f"{rel_path}[{idx}] ({sp}) empty example")
            for txt in (sp, en, ex_es, ex_en):
                if DUMMY_RE.search(txt) or MARKER_RE.search(txt):
                    errors.append(f"{rel_path}[{idx}] ({sp}) dummy pattern in '{txt}'")

            low = sp.lower()
            if low in global_spanish:
                errors.append(f"Duplicate Spanish word '{sp}'")
            global_spanish.add(low)

            if pos == "verb":
                conj = item.get("conjugations")
                if not isinstance(conj, dict):
                    errors.append(f"Verb '{sp}' missing conjugations")
                else:
                    for t in EXPECTED_TENSES:
                        t_map = conj.get(t)
                        if not isinstance(t_map, dict):
                            errors.append(f"Verb '{sp}' missing tense '{t}'")
                            continue
                        for p in EXPECTED_PRONOUNS:
                            if not str(t_map.get(p, "")).strip():
                                errors.append(f"Verb '{sp}' missing {t}/{p}")

    if len(global_spanish) < 3000:
        errors.append(f"Total unique Spanish words is {len(global_spanish)}; expected >= 3000")

    # Phrases
    with open(os.path.join(ROOT, "assets/data/phrases.json"), "r", encoding="utf-8") as f:
        phrases = json.load(f)
    phrase_counts = {}
    for p in phrases:
        cat = p["category_id"]
        phrase_counts[cat] = phrase_counts.get(cat, 0) + 1
        if not p["spanish"].strip() or not p["english"].strip() or not ARABIC_RE.search(p["arabic"]):
            errors.append(f"Phrase {p['id']} invalid")
    for cat in REQUIRED_CATEGORIES:
        if phrase_counts.get(cat, 0) < 20:
            errors.append(f"Category {cat} has {phrase_counts.get(cat, 0)} phrases (<20)")

    # Dialogues
    with open(os.path.join(ROOT, "assets/data/dialogues.json"), "r", encoding="utf-8") as f:
        dialogues = json.load(f)
    dlg_counts = {}
    for d in dialogues:
        cat = d["category_id"]
        dlg_counts[cat] = dlg_counts.get(cat, 0) + 1
        if len(d.get("turns", [])) < 2:
            errors.append(f"Dialogue {d['id']} has <2 turns")
    for cat in REQUIRED_CATEGORIES:
        if dlg_counts.get(cat, 0) < 2:
            errors.append(f"Category {cat} has {dlg_counts.get(cat, 0)} dialogues (<2)")

    # Roadmap
    with open(os.path.join(ROOT, "assets/data/roadmap.json"), "r", encoding="utf-8") as f:
        roadmap = json.load(f)
    milestones = roadmap.get("milestones", [])
    if len(milestones) < 16:
        errors.append(f"Expected >= 16 milestones, found {len(milestones)}")
    for m in milestones:
        if not m.get("word_ids") or len(m.get("situational_categories", [])) < 2:
            errors.append(f"Milestone {m.get('id')} incomplete")

    if errors:
        print(f"VALIDATION FAILED ({len(errors)} errors):")
        for e in errors[:25]:
            print("  -", e)
        sys.exit(1)

    print("DATASET VALIDATION PASSED:")
    for k, v in level_counts.items():
        print(f"  - {k}: {v} words")
    print(f"  - Total unique Spanish words: {len(global_spanish)}")
    print(f"  - Phrases: {len(phrases)} across {len(phrase_counts)} categories")
    print(f"  - Dialogues: {len(dialogues)} across {len(dlg_counts)} categories")
    print(f"  - Roadmap milestones: {len(milestones)}")


if __name__ == "__main__":
    main()
