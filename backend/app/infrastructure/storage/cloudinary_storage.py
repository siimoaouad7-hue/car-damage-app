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
