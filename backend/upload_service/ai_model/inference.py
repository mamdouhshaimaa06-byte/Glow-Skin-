import base64
import io
import os

import requests
from dotenv import load_dotenv
from PIL import Image

try:
    from inference_sdk import InferenceHTTPClient, InferenceConfiguration
except ImportError:
    InferenceHTTPClient = None
    InferenceConfiguration = None

load_dotenv()

# ============ الموديل القديم (skin type) ============
WORKSPACE_NAME = "bassant-mostafa"
SKIN_TYPE_WORKFLOW_ID = "skin-type-vskin-type-ng2uj-rqz6p-1-resnet50-t1-logic"
SKIN_TYPE_URL = f"https://serverless.roboflow.com/infer/workflows/{WORKSPACE_NAME}/{SKIN_TYPE_WORKFLOW_ID}"

# ============ الموديل الجديد (skin concerns) ============
SKIN_CONCERNS_WORKFLOW_ID = "2ndmodel-1-resnet50-t1-v2ndmodel-1-resnet50-t1-logic"

# Session واحد للاتصال (connection reuse)
_session = requests.Session()

# عميل Roboflow للموديل الجديد
_roboflow_client = None
if InferenceHTTPClient is not None:
    try:
        _roboflow_client = InferenceHTTPClient(
            api_url="https://serverless.roboflow.com",
            api_key=os.getenv("ROBOFLOW_API_KEY"),
        ).configure(
            InferenceConfiguration(api_key_transport="header")
        )
    except Exception as e:
        print(f"⚠️ Failed to init Roboflow client: {e}")


def _compress_image(image_path):
    """تصغير الصورة قبل الرفع (أسرع)."""
    img = Image.open(image_path).convert("RGB")
    if max(img.size) > 640:
        ratio = 640 / max(img.size)
        new_size = (int(img.width * ratio), int(img.height * ratio))
        img = img.resize(new_size, Image.Resampling.LANCZOS)

    buffer = io.BytesIO()
    img.save(buffer, format="JPEG", quality=85)
    return base64.b64encode(buffer.getvalue()).decode()


# ============ الموديل القديم (skin type) ============
def predict_skin_type(image_path):
    """Predict skin type using Roboflow API."""
    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")

    api_key = os.getenv("ROBOFLOW_API_KEY")
    if not api_key:
        raise RuntimeError("ROBOFLOW_API_KEY is missing in .env")

    image_b64 = _compress_image(image_path)

    resp = _session.post(
        SKIN_TYPE_URL,
        json={
            "api_key": api_key,
            "inputs": {"image": {"type": "base64", "value": image_b64}},
        },
        timeout=30,
    )
    resp.raise_for_status()

    prediction = resp.json()["outputs"][0]["predictions"]
    return {
        "skin_type": prediction["top"],
        "confidence": prediction["confidence"],
    }


# ============ الموديل الجديد (skin concerns) ============
def predict_skin_concerns(image_path):
    """Predict skin concerns using Roboflow SDK."""
    if _roboflow_client is None:
        raise RuntimeError(
            "inference-sdk not installed or ROBOFLOW_API_KEY missing. "
            "Run: pip install inference-sdk"
        )

    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")

    result = _roboflow_client.run_workflow(
        workspace_name=WORKSPACE_NAME,
        workflow_id=SKIN_CONCERNS_WORKFLOW_ID,
        images={"image": image_path},
        use_cache=True,
    )

    # 👇 اطبعي شكل الـ response عشان نعرف نستخرجه
    print(f"🔍 [SKIN_CONCERNS] Raw response: {result}")

    # ⚠️ شكل الـ response مش معروف — هنعالجه بعد ما نشوف الـ print
    return {"concerns": result}