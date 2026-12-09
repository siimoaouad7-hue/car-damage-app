import asyncio
import io

from app.domain.services.image_storage import ImageStorage
from app.infrastructure.storage.strip_metadata import strip_metadata


class CloudinaryImageStorage(ImageStorage):
    def __init__(self, cloud_name: str, api_key: str, api_secret: str, folder: str = "car_damages"):
        import cloudinary
        import cloudinary.uploader

        cloudinary.config(cloud_name=cloud_name, api_key=api_key, api_secret=api_secret)
        self._uploader = cloudinary.uploader
        self._folder = folder

    async def upload(self, image_bytes: bytes) -> str:
        result = await asyncio.to_thread(
            self._uploader.upload,
            io.BytesIO(strip_metadata(image_bytes)),
            folder=self._folder,
            resource_type="image",
        )
        return result["secure_url"]

    async def delete(self, url: str) -> None:
        await asyncio.to_thread(self._uploader.destroy, public_id_from_url(url), resource_type="image")


def public_id_from_url(url: str) -> str:
    """…/image/upload/v1712/car_damages/abc.jpg → car_damages/abc"""
    path = url.split("/upload/", 1)[1]
    if path.startswith("v") and path.split("/", 1)[0][1:].isdigit():
        path = path.split("/", 1)[1]
    return path.rsplit(".", 1)[0]
