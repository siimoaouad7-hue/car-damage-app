from abc import ABC, abstractmethod


class ImageStorage(ABC):
    """Stocke une image et retourne son URL (Cloudinary, disque local…)."""

    @abstractmethod
    async def upload(self, image_bytes: bytes) -> str: ...
