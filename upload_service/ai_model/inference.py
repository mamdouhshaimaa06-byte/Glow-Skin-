import base64
import os

import requests
from dotenv import load_dotenv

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

    with open(image_path, "rb") as f:
        image_b64 = base64.b64encode(f.read()).decode()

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