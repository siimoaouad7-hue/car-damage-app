import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from open_images_intact import CAR, CC_BY_2, eligible_ids, licensed  # noqa: E402


def _box(img, label=CAR, x=(0.0, 0.6), y=(0.0, 0.6), **flags):
    base = dict(IsTruncated="0", IsOccluded="0", IsGroupOf="0", IsDepiction="0", IsInside="0")
    base.update({k: str(v) for k, v in flags.items()})
    return dict(ImageID=img, LabelName=label, XMin=str(x[0]), XMax=str(x[1]), YMin=str(y[0]), YMax=str(y[1]), **base)


def test_eligible_keeps_only_whole_big_cars_and_at_most_two():
    rows = [
        _box("ok"),                                   # 36 % de l'image, rien de spécial
        _box("small", x=(0, 0.3), y=(0, 0.3)),        # 9 % : trop petite
        _box("cut", IsTruncated=1),                   # coupée par le bord
        _box("hidden", IsOccluded=1),                 # cachée
        _box("toy", IsDepiction=1),                   # dessin / jouet
        _box("crowd"), _box("crowd"), _box("crowd"),  # 3 voitures
        _box("person", label="/m/01g317"),            # pas une voiture
    ]
    assert eligible_ids(rows) == {"ok"}


def test_licence_must_be_exactly_cc_by_2_and_not_rotated():
    meta = [
        dict(ImageID="a", License=CC_BY_2, Rotation=""),
        dict(ImageID="b", License="https://creativecommons.org/licenses/by-sa/2.0/", Rotation=""),
        dict(ImageID="c", License=CC_BY_2, Rotation="90.0"),
        dict(ImageID="d", License=CC_BY_2, Rotation="0.0"),
        dict(ImageID="z", License=CC_BY_2, Rotation=""),  # pas dans la sélection
    ]
    assert [r["ImageID"] for r in licensed(meta, {"a", "b", "c", "d"})] == ["a", "d"]


def test_licence_read_from_flickr_page():
    from open_images_intact import licence_from_html
    assert licence_from_html('..."photo":{"id":"1","license":4,"owner"...') == "OK"
    assert licence_from_html('..."license":0,...') == "changée (code Flickr 0)"
    assert licence_from_html("<html>Page introuvable</html>") == "inconnu"
