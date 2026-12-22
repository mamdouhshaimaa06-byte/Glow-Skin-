"""GlowSkin - AI inference using Hugging Face (Gradio Client)."""

import logging
import os

from gradio_client import Client, handle_file
from dotenv import load_dotenv

load_dotenv()

log = logging.getLogger("upload_service.inference")

# ============ Hugging Face Spaces ============
HF_SKIN_TYPE_SPACE = "bassanthemdan/glow-skin-classifier-bassant"
HF_SKIN_CONCERNS_SPACE = "bassanthemdan/skin-problems-bassant"

# The Spaces run on ZeroGPU, which has a small daily quota for anonymous ("guest") calls.
# A Hugging Face access token (free account: huggingface.co/settings/tokens, type "Read")
# gives a much bigger quota. Put it in backend/.env as HF_TOKEN=hf_...
HF_TOKEN = os.getenv("HF_TOKEN") or None

# Clients (connection reuse)
_skin_type_client = None
_skin_concerns_client = None


def _get_skin_type_client():
    global _skin_type_client
    if _skin_type_client is None:
        _skin_type_client = Client(HF_SKIN_TYPE_SPACE, token=HF_TOKEN, verbose=False)
    return _skin_type_client


def _get_concerns_client():
    global _skin_concerns_client
    if _skin_concerns_client is None:
        _skin_concerns_client = Client(HF_SKIN_CONCERNS_SPACE, token=HF_TOKEN, verbose=False)
    return _skin_concerns_client


# ============ Skin Type ============
def predict_skin_type(image_path):
    """Predict skin type using Hugging Face Space."""
    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")

    client = _get_skin_type_client()

    result = client.predict(
        handle_file(image_path),
        api_name="/predict",
    )

    log.debug("[HF skin type] raw result: %s", result)

    # result = (string, dict)
    if isinstance(result, tuple) and len(result) >= 2:
        data = result[1]  # second item is the dict
        if isinstance(data, dict):
            skin_type = data.get("label", "unknown")
            confidences = data.get("confidences", [])
            if confidences and len(confidences) > 0:
                confidence = confidences[0].get("confidence", 0.0)
            else:
                confidence = 0.0
        else:
            skin_type = "unknown"
            confidence = 0.0
    else:
        skin_type = "unknown"
        confidence = 0.0

    return {
        "skin_type": skin_type,
        "confidence": float(confidence),
    }


# ============ Skin Concerns ============
def predict_skin_concerns(image_path):
    """Predict skin concerns using Hugging Face Space (Skin Problems)."""
    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")

    client = _get_concerns_client()

    result = client.predict(
        handle_file(image_path),
        api_name="/predict_skin_problems",
    )

    log.debug("[HF concerns] raw result: %s", result)

    # الـ result = (dict, dict)
    if isinstance(result, tuple) and len(result) >= 2:
        data = result[0]  # first item holds the confidences
        if isinstance(data, dict):
            confidences = data.get("confidences", [])
            # نرجع كل الـ concerns اللي ثقتها > 0.1 (10%)
            concerns = [
                {
                    "name": c.get("label", "unknown"),
                    "confidence": float(c.get("confidence", 0.0)),
                }
                for c in confidences
                if c.get("confidence", 0.0) > 0.1
            ]
            # ترتيب حسب الثقة (الأعلى الأول)
            concerns.sort(key=lambda x: x["confidence"], reverse=True)
            return {"concerns": concerns}

    return {"concerns": []}
    

# ============ AI provider switch ============
# AI_PROVIDER in backend/.env:
#   huggingface (default) | local (ResNet50 .pth files on this machine) | mock (fixed result, for testing)
AI_PROVIDER = os.getenv("AI_PROVIDER", "huggingface").strip().lower()
log.warning("AI_PROVIDER=%s", AI_PROVIDER)

if AI_PROVIDER == "local":
    try:
        from upload_service.ai_model.local_model import predict_skin_type, predict_skin_concerns
    except ImportError:
        from ai_model.local_model import predict_skin_type, predict_skin_concerns

elif AI_PROVIDER == "mock":
    import time

    def predict_skin_type(image_path):
        time.sleep(1)
        return {"skin_type": "oily", "confidence": 0.82}

    def predict_skin_concerns(image_path):
        time.sleep(1)
        return {"concerns": [
            {"name": "acne", "confidence": 0.91},
            {"name": "dark_spots", "confidence": 0.67},
        ]}