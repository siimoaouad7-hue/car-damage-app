import asyncio
import uuid
from pathlib import Path

from app.domain.services.image_storage import ImageStorage


class LocalImageStorage(ImageStorage):
    """Stockage sur disque, pour le développement sans Cloudinary."""

    def __init__(self, directory: str = "uploads"):
        self._dir = Path(directory)

    async def upload(self, image_bytes: bytes) -> str:
        path = self._dir / f"{uuid.uuid4()}.jpg"
        await asyncio.to_thread(self._write, path, image_bytes)
        return path.as_posix()

    def _write(self, path: Path, data: bytes) -> None:
        self._dir.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
