import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from prepare_damage_data import (  # noqa: E402
    ClassTranslator, DuplicateGrouper, GroupSplitter, ImageHasher, Obj, Sample,
    box_to_polygon, exclude_near, roboflow_origin,
)

SQ = [0.1, 0.1, 0.2, 0.1, 0.2, 0.2]


def _img(path: Path, seed: int, flip=False) -> Path:
    # image floue aléatoire : assez de structure pour un pHash stable
    arr = np.random.default_rng(seed).integers(0, 255, (16, 16, 3), dtype=np.uint8)
    im = Image.fromarray(arr).resize((256, 256), Image.BICUBIC)
    (ImageOps.mirror(im) if flip else im).save(path)
    return path


def test_translation_keeps_our_types_and_drops_empty():
    t = ClassTranslator({"hitl": {"Dent": "dent", "Cracked": "crack"}})
    s = t.translate(Sample("hitl", Path("a.jpg"), [Obj("Dent", SQ), Obj("Flaking", SQ)]))
    assert [o.label for o in s.objects] == ["dent"] and s.types == {"dent"}
    assert t.translate(Sample("hitl", Path("b.jpg"), [Obj("Flaking", SQ)])) is None
    assert t.translate(Sample("autre", Path("c.jpg"), [Obj("Dent", SQ)])) is None


def test_box_to_polygon():
    assert box_to_polygon(10, 20, 30, 40, 100, 200) == [0.1, 0.1, 0.4, 0.1, 0.4, 0.3, 0.1, 0.3]


def test_roboflow_origin():
    assert roboflow_origin("461_jpeg.rf.f392c3.jpg") == "461_jpeg"


def test_flipped_copy_and_same_origin_are_grouped(tmp_path):
    a = _img(tmp_path / "a.png", 1)
    a_flip = _img(tmp_path / "a_flip.png", 1, flip=True)
    other = _img(tmp_path / "b.png", 2)
    aug1, aug2 = _img(tmp_path / "c1.png", 3), _img(tmp_path / "c2.png", 4)
    samples = [Sample("x", a, [], origin="a"), Sample("y", a_flip, [], origin="a_flip"),
               Sample("x", other, [], origin="b"),
               Sample("rf", aug1, [], origin="7_jpg"), Sample("rf", aug2, [], origin="7_jpg")]
    groups = {frozenset(s.path.name for s in g) for g in DuplicateGrouper(ImageHasher()).group(samples)}
    assert groups == {frozenset({"a.png", "a_flip.png"}), frozenset({"b.png"}), frozenset({"c1.png", "c2.png"})}


def test_split_keeps_groups_whole_and_ratios():
    types = ["dent"] * 120 + ["scratch"] * 60 + ["crack"] * 20
    groups = [[Sample("b", Path(f"{i}_{k}.jpg"), [], types={t}) for k in range(i % 3 + 1)]
              for i, t in enumerate(types)]
    out = GroupSplitter().split(groups)
    seen = [id(g) for part in out.values() for g in part]
    assert len(seen) == len(set(seen)) == len(groups)
    n = len(groups)
    assert abs(len(out["train"]) / n - 0.70) < 0.03
    assert abs(len(out["val"]) / n - 0.15) < 0.03
    assert abs(len(out["test"]) / n - 0.15) < 0.03
    assert any(t == "crack" for g in out["test"] for s in g for t in s.types)  # le type rare est aussi en test


def test_app_test_photos_are_excluded(tmp_path):
    cands = [_img(tmp_path / "c1.png", 10), _img(tmp_path / "c2.png", 11)]
    app = [_img(tmp_path / "voiture-bleue.png", 10, flip=True)]
    kept, excluded = exclude_near(cands, app, ImageHasher())
    assert kept == [cands[1]] and excluded == [cands[0]]


def test_split_report_counts_one_photo_per_group_in_val_and_intact_row():
    from prepare_damage_data import split_report
    a = Sample("b", Path("a.jpg"), [Obj("dent", SQ), Obj("dent", SQ)], source_split="test", types={"dent"})
    a_aug = Sample("b", Path("a_aug.jpg"), [Obj("dent", SQ)], source_split="train", types={"dent"})
    car = Sample("open_images", Path("car.jpg"), [])
    rep = split_report({"train": [[a, a_aug]], "val": [[a, a_aug], [car]], "test": []}, ["dent", "scratch"])
    assert rep["train"]["photos"] == {"dent": 2, "scratch": 0, "intactes": 0, "total": 2}
    assert rep["val"]["photos"] == {"dent": 1, "scratch": 0, "intactes": 1, "total": 2}
    assert rep["val"]["annotations"]["dent"] == 2 and rep["val"]["copies_retirees"] == 1


def test_check_written_flags_missing_label_and_unknown_class(tmp_path):
    from prepare_damage_data import check_written
    for split in ("train", "val"):
        (tmp_path / "images" / split).mkdir(parents=True)
        (tmp_path / "labels" / split).mkdir(parents=True)
    (tmp_path / "images" / "train" / "ok.jpg").write_bytes(b"x")
    (tmp_path / "labels" / "train" / "ok.txt").write_text("")          # intacte : étiquette vide
    (tmp_path / "images" / "train" / "bad.jpg").write_bytes(b"x")
    (tmp_path / "labels" / "train" / "bad.txt").write_text("7 0 0 1 1 1 0")
    (tmp_path / "images" / "val" / "lost.jpg").write_bytes(b"x")
    assert sorted(check_written(tmp_path, 6)) == ["classe inconnue dans bad.txt", "étiquette manquante : lost.jpg"]


def test_grouper_links_pair_seen_only_from_the_second_photo():
    # B est proche de A retourné, mais A n'est proche ni de B ni de B retourné : lien à sens unique
    class FakeHasher:
        def hashes(self, paths):
            return np.array([[0x0, 0xFFFFFFFF], [0xFFFFFFFF, 0xFFFFFFFFFFFF]], dtype=np.uint64)
    a, b = Sample("x", Path("a.jpg"), [], origin="a"), Sample("x", Path("b.jpg"), [], origin="b")
    assert len(DuplicateGrouper(FakeHasher()).group([a, b])) == 1
