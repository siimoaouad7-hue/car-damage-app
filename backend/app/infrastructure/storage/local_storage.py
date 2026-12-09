import asyncio
import uuid
from pathlib import Path

from app.domain.services.image_storage import ImageStorage
from app.infrastructure.storage.strip_metadata import strip_metadata


class LocalImageStorage(ImageStorage):
    """Stockage sur disque, pour le développement sans Cloudinary."""

    def __init__(self, directory: str = "uploads"):
        self._dir = Path(directory)

    async def upload(self, image_bytes: bytes) -> str:
        path = self._dir / f"{uuid.uuid4()}.jpg"
        await asyncio.to_thread(self._write, path, strip_metadata(image_bytes))
        return path.as_posix()

    async def delete(self, url: str) -> None:
        path = Path(url)
        if path.parent.resolve() == self._dir.resolve():  # jamais hors du dossier des photos
            await asyncio.to_thread(path.unlink, missing_ok=True)

    def _write(self, path: Path, data: bytes) -> None:
        self._dir.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
