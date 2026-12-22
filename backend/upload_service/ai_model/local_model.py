"""GlowSkin - AI inference with the local ResNet50 models (PyTorch, CPU).

Used when backend/.env has AI_PROVIDER=local.
The two .pth files go in upload_service/ai_model/weights/ (NOT committed to GitHub).

Returns the same shape as the Hugging Face provider, so nothing else changes:
    predict_skin_type(path)     -> {"skin_type": "oily", "confidence": 0.82}
    predict_skin_concerns(path) -> {"concerns": [{"name": "acne", "confidence": 0.91}, ...]}
"""

import logging
import os
import time

import torch
from PIL import Image
from torchvision import models, transforms

log = logging.getLogger("upload_service.local_model")

WEIGHTS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "weights")
SKIN_TYPE_FILE = os.getenv("SKIN_TYPE_MODEL", "skin_type_resnet50_final.pth")
CONCERNS_FILE = os.getenv("SKIN_CONCERNS_MODEL", "skin_concerns_resnet50_updated.pth")

# concerns below this are not returned at all (same as the Hugging Face provider);
# scoring.py then keeps only the ones >= MIN_CONFIDENCE
MIN_RETURNED = 0.1

IMAGENET_MEAN = [0.485, 0.456, 0.406]
IMAGENET_STD = [0.229, 0.224, 0.225]


def _load(file_name):
    """Build a ResNet50, put the trained weights in it, and read the saved class names."""
    path = os.path.join(WEIGHTS_DIR, file_name)
    if not os.path.isfile(path):
        raise FileNotFoundError(f"Model file not found: {path}")

    ckpt = torch.load(path, map_location="cpu", weights_only=False)
    class_names = list(ckpt["class_names"])
    size = int(ckpt.get("image_size", 224))

    # mean / std: from the file if saved there, otherwise ImageNet (used to train ResNet50)
    prep = ckpt.get("preprocessing") or {}
    mean = prep.get("mean", IMAGENET_MEAN) if isinstance(prep, dict) else IMAGENET_MEAN
    std = prep.get("std", IMAGENET_STD) if isinstance(prep, dict) else IMAGENET_STD

    model = models.resnet50(weights=None)
    model.fc = torch.nn.Linear(model.fc.in_features, len(class_names))
    model.load_state_dict(ckpt["model_state_dict"])
    model.eval()

    tf = transforms.Compose([
        transforms.Resize((size, size)),
        transforms.ToTensor(),
        transforms.Normalize(mean, std),
    ])
    log.info("Loaded %s: classes=%s size=%s preprocessing=%s", file_name, class_names, size, prep)
    return model, tf, class_names


# Load both models ONCE when the service starts (warm-up):
# the first user does not wait for loading (removes the cold start we saw with Hugging Face).
_t = time.time()
_type_model, _type_tf, _type_classes = _load(SKIN_TYPE_FILE)
_concern_model, _concern_tf, _concern_classes = _load(CONCERNS_FILE)
log.info("Local models ready in %.1fs", time.time() - _t)


def _scores(model, tf, image_path):
    """Image -> softmax scores (one per class, they add up to 1)."""
    if not os.path.isfile(image_path):
        raise FileNotFoundError(f"Image not found: {image_path}")
    img = Image.open(image_path).convert("RGB")
    x = tf(img).unsqueeze(0)
    with torch.inference_mode():
        return torch.softmax(model(x), dim=1)[0].tolist()


def predict_skin_type(image_path):
    probs = _scores(_type_model, _type_tf, image_path)
    best = max(range(len(probs)), key=lambda i: probs[i])
    return {"skin_type": _type_classes[best], "confidence": float(probs[best])}


def predict_skin_concerns(image_path):
    # softmax scores for ALL 5 classes (no argmax), highest first
    probs = _scores(_concern_model, _concern_tf, image_path)
    concerns = [
        {"name": name, "confidence": float(p)}
        for name, p in zip(_concern_classes, probs)
        if p > MIN_RETURNED
    ]
    concerns.sort(key=lambda c: c["confidence"], reverse=True)
    return {"concerns": concerns}
