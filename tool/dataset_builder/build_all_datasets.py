import json
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", ".."))
OUT_DIR = os.path.join(ROOT_DIR, "assets", "data")

sys.path.insert(0, SCRIPT_DIR)

import spanish_morphology as sm
import a1_batch1
import a1_batch2
import a2_batch1
import a2_batch2
import b1_batch1
import b1_batch2
import b2_batch1
import b2_batch2
import data_phrases
import data_dialogues
import data_roadmap


def build_word_entry(word_tuple, entry_id: str, cefr: str) -> dict:
    spanish, pos, explicit_gender, english, arabic, ex_es, ex_en, ex_ar, ff_note = word_tuple
    spanish_clean = spanish.strip()
    article, gender = sm.infer_article_and_gender(spanish_clean, pos, explicit_gender)
    phonetic = sm.spanish_to_ipa(spanish_clean)
    conjugations = sm.conjugate_verb(spanish_clean) if pos == "verb" else None
    is_ff = bool(ff_note and str(ff_note).strip())
    return {
        "id": entry_id,
        "spanish": spanish_clean,
        "article": article,
        "gender": gender,
        "pos": pos.strip(),
        "cefr": cefr,
        "phonetic": phonetic,
        "english": english.strip(),
        "arabic": arabic.strip(),
        "example_es": ex_es.strip(),
        "example_en": ex_en.strip(),
        "example_ar": ex_ar.strip(),
        "is_false_friend": is_ff,
        "false_friend_note": ff_note.strip() if is_ff else None,
        "conjugations": conjugations,
    }


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    global_seen_norm = set()
    global_seen_lower = set()

    def take_unique(pools, target_count):
        collected = []
        for pool in pools:
            for item in pool:
                sp = item[0].strip()
                norm = sm.normalize_spanish(sp)
                low = sp.lower()
                if norm in global_seen_norm or low in global_seen_lower:
                    continue
                global_seen_norm.add(norm)
                global_seen_lower.add(low)
                collected.append(item)
                if len(collected) == target_count:
                    return collected
        return collected

    a1_raw = take_unique([a1_batch1.WORDS, a1_batch2.WORDS], 500)
    a2_raw = take_unique([a2_batch1.WORDS, a2_batch2.WORDS], 600)
    b1_raw = take_unique([b1_batch1.WORDS, b1_batch2.WORDS], 900)
    b2_raw = take_unique([b2_batch1.WORDS, b2_batch2.WORDS, b1_batch2.WORDS], 1000)

    levels = [
        ("A1", "words_a1.json", "a1", a1_raw),
        ("A2", "words_a2.json", "a2", a2_raw),
        ("B1", "words_b1.json", "b1", b1_raw),
        ("B2", "words_b2.json", "b2", b2_raw),
    ]

    word_ids_by_cefr = {}
    for cefr, filename, prefix, raw_list in levels:
        entries = []
        ids = []
        for idx, item in enumerate(raw_list, start=1):
            eid = f"{prefix}_{idx:04d}"
            ids.append(eid)
            entries.append(build_word_entry(item, eid, cefr))
        word_ids_by_cefr[cefr] = ids
        out_path = os.path.join(OUT_DIR, filename)
        with open(out_path, "w", encoding="utf-8") as f:
            json.dump(entries, f, ensure_ascii=False, indent=2)
        print(f"Wrote {len(entries)} entries -> {out_path}")

    # Build phrases.json (200 entries)
    phrases_out = []
    for idx, item in enumerate(data_phrases.PHRASES, start=1):
        cat_id, cat_title, cefr, sp, en, ar, note_ar, is_hard = item
        phrases_out.append({
            "id": f"phr_{idx:03d}",
            "category_id": cat_id,
            "category_title": cat_title,
            "cefr": cefr,
            "spanish": sp.strip(),
            "phonetic": sm.spanish_to_ipa(sp),
            "english": en.strip(),
            "arabic": ar.strip(),
            "cultural_note_ar": note_ar.strip(),
            "is_hard": bool(is_hard),
        })
    phrases_path = os.path.join(OUT_DIR, "phrases.json")
    with open(phrases_path, "w", encoding="utf-8") as f:
        json.dump(phrases_out, f, ensure_ascii=False, indent=2)
    print(f"Wrote {len(phrases_out)} entries -> {phrases_path}")

    # Build dialogues.json (20 entries)
    dialogues_path = os.path.join(OUT_DIR, "dialogues.json")
    with open(dialogues_path, "w", encoding="utf-8") as f:
        json.dump(data_dialogues.DIALOGUES, f, ensure_ascii=False, indent=2)
    print(f"Wrote {len(data_dialogues.DIALOGUES)} entries -> {dialogues_path}")

    # Build roadmap.json (16 milestones mapping all 3,000 word IDs)
    offsets = {"A1": 0, "A2": 0, "B1": 0, "B2": 0}
    milestones_out = []
    for ms in data_roadmap.MILESTONES:
        cefr = ms["cefr"]
        target = ms["vocab_count_target"]
        start = offsets[cefr]
        end = start + target
        offsets[cefr] = end
        ms_copy = dict(ms)
        ms_copy["word_ids"] = word_ids_by_cefr[cefr][start:end]
        milestones_out.append(ms_copy)

    roadmap_path = os.path.join(OUT_DIR, "roadmap.json")
    with open(roadmap_path, "w", encoding="utf-8") as f:
        json.dump({"milestones": milestones_out}, f, ensure_ascii=False, indent=2)
    print(f"Wrote {len(milestones_out)} milestones -> {roadmap_path}")


if __name__ == "__main__":
    main()
