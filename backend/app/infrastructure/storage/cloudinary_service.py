import os
import io
import base64
import asyncio
from app.core.config import settings


class CloudinaryService:
    def __init__(self):
        self._use_mock = settings.CLOUDINARY_API_KEY in ("placeholder", "", None)
        if not self._use_mock:
            import cloudinary
            import cloudinary.uploader
            cloudinary.config(
                cloud_name=settings.CLOUDINARY_CLOUD_NAME,
                api_key=settings.CLOUDINARY_API_KEY,
                api_secret=settings.CLOUDINARY_API_SECRET,
            )
            self._uploader = cloudinary.uploader

    async def upload(self, image_bytes: bytes) -> str:
        if self._use_mock:
            # Sauvegarde locale + retourne URL de base64 (demo)
            os.makedirs("uploads", exist_ok=True)
            import uuid
            filename = f"uploads/{uuid.uuid4()}.jpg"
            with open(filename, "wb") as f:
                f.write(image_bytes)
            b64 = base64.b64encode(image_bytes).decode()
            return f"data:image/jpeg;base64,{b64[:100]}..."  # tronqué pour la lisibilité

        result = await asyncio.to_thread(
            self._uploader.upload,
            io.BytesIO(image_bytes),
            folder="car_damages",
            resource_type="image",
        )
        return result["secure_url"]
