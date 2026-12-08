"""
Évaluation du modèle des dégâts : validation, puis TEST (à lancer une seule fois par modèle).

Usage (depuis la racine du dépôt) :
  py -3.12 ml/evaluate_damage.py --run run_v1
Écrit ml/models/degats/<run>/evaluation.json et des exemples annotés dans <run>/exemples/.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np

ML = Path(__file__).resolve().parent
UNIFIE = ML / "datasets" / "degats" / "unifie"
PROJECT = ML / "models" / "degats"


def per_class(metric, names: dict) -> dict:
    """Précision, rappel, mAP50 par classe (au seuil qui maximise le F1, comme Ultralytics)."""
    return {names[c]: {"precision": round(float(metric.p[i]), 3), "rappel": round(float(metric.r[i]), 3),
                       "mAP50": round(float(metric.ap50[i]), 3)}
            for i, c in enumerate(metric.ap_class_index)}


def pick_threshold(px, p_curve, r_curve, target_precision=0.85):
    """Plus petit seuil où la précision moyenne atteint la cible ; sinon celui de la meilleure précision."""
    p, r = p_curve.mean(0), r_curve.mean(0)
    ok = np.nonzero(p >= target_precision)[0]
    i = int(ok[0]) if len(ok) else int(p.argmax())
    return float(px[i]), float(p[i]), float(r[i])


def gt_classes(img: Path) -> set[int]:
    label = UNIFIE / "labels" / img.parent.name / f"{img.stem}.txt"
    return {int(l.split()[0]) for l in label.read_text(encoding="utf-8").splitlines() if l.strip()}


def main(run: str):
    from PIL import Image
    from ultralytics import YOLO

    run_dir = PROJECT / run
    model = YOLO(str(run_dir / "weights" / "best.pt"))
    names = model.names
    out = {}
    for split in ("val", "test"):
        m = model.val(data=str(UNIFIE / "data.yaml"), split=split, imgsz=640, batch=8, device=0,
                      plots=False, verbose=False, project=str(run_dir), name=f"eval_{split}", exist_ok=True)
        out[split] = {"masque": per_class(m.seg, names), "boite": per_class(m.box, names),
                      "mAP50_masque": round(float(m.seg.map50), 3), "mAP50_boite": round(float(m.box.map50), 3)}
        if split == "test":
            conf, p, r = pick_threshold(m.seg.px, m.seg.p_curve, m.seg.r_curve)
            out["seuil"] = {"conf": round(conf, 3), "precision_moyenne": round(p, 3), "rappel_moyen": round(r, 3)}

    # fausses alertes sur les voitures intactes du test, et exemples annotés
    test_imgs = sorted((UNIFIE / "images" / "test").iterdir())
    intact = [p for p in test_imgs if p.name.startswith("open_images__")]
    out["fausses_alertes_intactes"] = {}
    for conf in (out["seuil"]["conf"], 0.25):
        res = model.predict([str(p) for p in intact], conf=conf, imgsz=640, device=0, verbose=False)
        out["fausses_alertes_intactes"][str(conf)] = {
            "photos_avec_alerte": sum(len(x.boxes) > 0 for x in res), "sur": len(intact),
            "detections": sum(len(x.boxes) for x in res)}

    ex_dir = run_dir / "exemples"
    ex_dir.mkdir(exist_ok=True)
    good, bad = [], []
    for img in test_imgs:
        x = model.predict(str(img), conf=out["seuil"]["conf"], imgsz=640, device=0, verbose=False)[0]
        found, want = {int(c) for c in x.boxes.cls.tolist()}, gt_classes(img)
        (good if found == want else bad).append((img, x))
        if len(good) >= 4 and len(bad) >= 4:
            break
    for tag, items in (("reussite", good[:4]), ("rate", bad[:4])):
        for k, (img, x) in enumerate(items, 1):
            Image.fromarray(x.plot()[..., ::-1]).save(ex_dir / f"{tag}_{k}_{img.stem[:40]}.jpg")
    (run_dir / "evaluation.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(out, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", default="run_v1")
    main(ap.parse_args().run)
