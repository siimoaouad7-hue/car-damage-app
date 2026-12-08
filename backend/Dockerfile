FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y libgl1 libglib2.0-0 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# En ligne : YOLO obligatoire (le serveur refuse de démarrer sans modèle au lieu
# de passer en silence sur le détecteur factice). Le modèle n'est pas dans l'image :
# monter best.pt et indiquer son chemin avec PARTS_MODEL_PATH.
ENV ENVIRONMENT=production DAMAGE_DETECTOR=yolo

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
