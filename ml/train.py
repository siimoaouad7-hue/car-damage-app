from ultralytics import YOLO


def train():
    model = YOLO("yolov8n.pt")  # partir du modèle pré-entraîné nano
    model.train(
        data="datasets/car_damage.yaml",
        epochs=100,
        imgsz=640,
        batch=16,
        name="car_damage_v1",
        project="models",
    )


if __name__ == "__main__":
    train()
