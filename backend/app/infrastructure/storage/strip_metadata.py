import io

from PIL import Image, ImageOps, UnidentifiedImageError

from app.domain.exceptions import InvalidImageError


def strip_metadata(image_bytes: bytes) -> bytes:
    """Réenregistre la photo sans ses métadonnées (position GPS, modèle du
    téléphone, date…) avant de la stocker : ce sont des données personnelles.

    L'orientation EXIF est d'abord appliquée aux pixels, sinon la photo
    stockée apparaîtrait tournée une fois l'EXIF retiré."""
    try:
        img = Image.open(io.BytesIO(image_bytes))
    except UnidentifiedImageError as e:
        raise InvalidImageError("image_unreadable") from e  # fichier corrompu
    with img:
        fmt = img.format
        upright = ImageOps.exif_transpose(img)
        out = io.BytesIO()
        # Pillow n'écrit aucune métadonnée si on ne lui en passe pas.
        upright.save(out, format=fmt, quality=90)
        return out.getvalue()
