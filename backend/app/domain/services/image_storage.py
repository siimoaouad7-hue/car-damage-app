from abc import ABC, abstractmethod


class ImageStorage(ABC):
    """Stocke une image et retourne son URL (Cloudinary, disque local…)."""

    @abstractmethod
    async def upload(self, image_bytes: bytes) -> str: ...

    @abstractmethod
    async def delete(self, url: str) -> None:
        """Efface une image envoyée par upload (rien si elle n'existe plus)."""
