import base64
import io
import os

import requests
from dotenv import load_dotenv
from PIL import Image

load_dotenv()

WORKSPACE_NAME = "bassant-mostafa"
WORKFLOW_ID = "skin-type-vskin-type-ng2uj-rqz6p-1-resnet50-t1-logic"
URL = f"https://serverless.roboflow.com/infer/workflows/{WORKSPACE_NAME}/{WORKFLOW_ID}"


def predict_skin_type(image_path):
    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")

    api_key = os.getenv("ROBOFLOW_API_KEY")
    if not api_key:
        raise RuntimeError("ROBOFLOW_API_KEY is missing in .env")

    # 👇 التعديل الوحيد: تصغير الصورة قبل الرفع
    img = Image.open(image_path).convert("RGB")
    if max(img.size) > 640:
        ratio = 640 / max(img.size)
        new_size = (int(img.width * ratio), int(img.height * ratio))
        img = img.resize(new_size, Image.Resampling.LANCZOS)

    buffer = io.BytesIO()
    img.save(buffer, format="JPEG", quality=85)
    image_b64 = base64.b64encode(buffer.getvalue()).decode()

    resp = requests.post(
        URL,
        json={
            "api_key": api_key,
            "inputs": {"image": {"type": "base64", "value": image_b64}},
        },
        timeout=60,
    )
    resp.raise_for_status()

    prediction = resp.json()["outputs"][0]["predictions"]
    return {
        "skin_type": prediction["top"],
        "confidence": prediction["confidence"],
    }