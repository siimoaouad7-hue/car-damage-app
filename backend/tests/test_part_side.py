"""Côté gauche / droit déduit de la position des boîtes (logique pure)."""
from app.domain.entities.damage import DetectedDamage
from app.domain.entities.part import names_with_side
from app.domain.services.part_side import PartSideResolver


def dmg(label, x1, x2):
    return DetectedDamage(label, 0.9, bbox=[x1, 0.0, x2, 100.0])


def sides(damages):
    return {(d.part_label, d.bbox[0]): d.side for d in PartSideResolver().resolve(damages)}


def test_front_view_is_mirrored():
    # De face : le phare à gauche de l'image est le phare DROIT de la voiture.
    out = sides([dmg("hood", 200, 800), dmg("front_light", 100, 250), dmg("front_light", 750, 900)])
    assert out[("front_light", 100)] == "right"
    assert out[("front_light", 750)] == "left"
    assert out[("hood", 200)] is None  # pièce sans côté


def test_back_view_is_not_mirrored():
    out = sides([dmg("trunk", 200, 800), dmg("back_light", 100, 250), dmg("back_light", 750, 900)])
    assert out[("back_light", 100)] == "left"
    assert out[("back_light", 750)] == "right"


def test_profile_with_front_on_the_left_shows_left_flank():
    out = sides([dmg("front_light", 0, 100), dmg("front_door", 300, 500),
                 dmg("back_door", 500, 700), dmg("back_light", 900, 1000)])
    assert set(out.values()) == {"left"}


def test_profile_with_front_on_the_right_shows_right_flank():
    out = sides([dmg("back_door", 300, 500), dmg("front_door", 500, 700)])
    assert set(out.values()) == {"right"}


def test_single_part_has_no_side():
    out = sides([dmg("front_door", 300, 500)])
    assert out[("front_door", 300)] is None


def test_part_near_center_has_no_side():
    out = sides([dmg("hood", 0, 1000), dmg("mirror", 480, 520)])
    assert out[("mirror", 480)] is None


def test_names_with_side():
    names = {"fr": "Rétroviseur", "ar": "المرآة الجانبية", "en": "Side mirror"}
    assert names_with_side(names, "right")["en"] == "Side mirror (right side)"
    assert names_with_side(names, None) == names


def test_rotated_photo_gets_no_side():
    # Vue arrière tournée d'un quart de tour : les deux feux sont l'un au-dessus de l'autre.
    lights = [DetectedDamage("back_light", 0.9, bbox=[236, 531, 378, 612]),
              DetectedDamage("back_light", 0.9, bbox=[285, 47, 428, 110])]
    out = PartSideResolver().resolve([DetectedDamage("back_bumper", 0.9, bbox=[26, 0, 314, 617])] + lights)
    assert all(d.side is None for d in out)
