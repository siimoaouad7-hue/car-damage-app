import io

from PIL import Image

from app.infrastructure.storage.strip_metadata import strip_metadata

GPS_IFD = 0x8825
ORIENTATION = 0x0112


def _jpeg_with_gps_and_rotation() -> bytes:
    exif = Image.Exif()
    exif[ORIENTATION] = 6  # « tourner de 90° » : photo prise téléphone en portrait
    exif[GPS_IFD] = {1: "N", 2: (34.0, 41.0, 0.0), 3: "W", 4: (1.0, 54.0, 0.0)}  # Oujda
    out = io.BytesIO()
    Image.new("RGB", (40, 20), "red").save(out, format="JPEG", exif=exif)
    return out.getvalue()


def test_gps_is_removed_and_orientation_kept():
    clean = Image.open(io.BytesIO(strip_metadata(_jpeg_with_gps_and_rotation())))
    assert clean.format == "JPEG"
    assert not clean.getexif()                # plus aucune métadonnée, GPS compris
    assert clean.size == (20, 40)             # rotation appliquée aux pixels


def test_png_stays_png():
    out = io.BytesIO()
    Image.new("RGB", (8, 8)).save(out, format="PNG")
    assert Image.open(io.BytesIO(strip_metadata(out.getvalue()))).format == "PNG"


def test_corrupted_photo_is_refused_cleanly():
    import pytest

    from app.domain.exceptions import InvalidImageError

    with pytest.raises(InvalidImageError):
        strip_metadata(b"\xff\xd8\xff" + b"pas une photo")
