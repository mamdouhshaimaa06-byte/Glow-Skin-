"""Photo quality validation before saving or sending an image to the AI model."""

import logging
import os
import time
import cv2
import numpy as np
from PIL import Image, ImageOps


log = logging.getLogger("upload_service.quality")

# -------------------- Quality thresholds --------------------

MIN_SIDE = 320
DARK_BELOW = 40
BRIGHT_ABOVE = 230
BLUR_BELOW = 50

MIN_FACE_AREA_RATIO = 0.03

ANALYSIS_WIDTH = 640
YUNET_SCORE = 0.85

MODEL_PATH = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "models",
    "face_detection_yunet_2023mar.onnx",
)


# -------------------- Load YuNet model --------------------

_yunet = None

if not hasattr(cv2, "FaceDetectorYN"):
    log.error("OpenCV FaceDetectorYN is not available.")

elif not os.path.exists(MODEL_PATH):
    log.error(f"YuNet model not found: {MODEL_PATH}")

else:
    try:
        _yunet = cv2.FaceDetectorYN.create(
            MODEL_PATH,
            "",
            (320, 320),
            YUNET_SCORE,
            0.3,
            5000,
        )

        log.info("YuNet face detector loaded successfully.")

    except Exception as exc:
        log.error(f"YuNet loading failed: {exc}")


# -------------------- Helper functions --------------------

def _result(ok, code=None, message=None, metrics=None):
    return {
        "ok": ok,
        "code": code,
        "message": message,
        "metrics": metrics or {},
    }


# -------------------- Face detection --------------------

def _detect_yunet(rgb: np.ndarray):
    """Detect faces in portrait and landscape images."""

    if _yunet is None:
        return []

    bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)

    height, width = bgr.shape[:2]

    # Set the actual dimensions of the image.
    _yunet.setInputSize((width, height))

    _, faces = _yunet.detect(bgr)

    if faces is None:
        log.debug("YuNet: No faces detected.")
        return []

    detected_faces = []

    for face in faces:
        face_width = int(face[2])
        face_height = int(face[3])
        confidence = float(face[14])

        log.debug(
            f"YuNet detection: "
            f"width={face_width}, "
            f"height={face_height}, "
            f"confidence={confidence:.3f}"
        )

        if confidence >= YUNET_SCORE:
            detected_faces.append(
                (face_width, face_height)
            )

    return detected_faces


def _detect_faces(rgb: np.ndarray):
    """Use YuNet only."""

    if _yunet is None:
        return [], "yunet_unavailable"

    return _detect_yunet(rgb), "yunet"


# -------------------- Main quality check --------------------

def check_image_quality(pil_image: Image.Image) -> dict:

    # 👇 قياس exif_transpose
    t0 = time.time()

    # 1. Correct image orientation
    img = ImageOps.exif_transpose(pil_image).convert("RGB")

    log.debug(f"⏱️ [QUALITY] exif_transpose: {(time.time() - t0) * 1000:.0f}ms")

    width, height = img.size

    metrics = {
        "width": width,
        "height": height,
        "orientation": (
            "landscape" if width > height else "portrait"
        ),
    }

    log.debug(
        f"Original image: {width}x{height}, "
        f"orientation={metrics['orientation']}"
    )

    # 2. Check resolution
    if min(width, height) < MIN_SIDE:
        return _result(
            False,
            "low_resolution",
            "Image resolution is too low. Please upload a higher-quality image.",
            metrics,
        )

    # 👇 قياس resize
    t1 = time.time()

    # 3. Resize while preserving aspect ratio
    # The longest dimension will be at most ANALYSIS_WIDTH.
    scale = min(
        1.0,
        ANALYSIS_WIDTH / max(width, height)
    )

    new_width = int(width * scale)
    new_height = int(height * scale)

    analysis_img = img.resize(
        (new_width, new_height),
        Image.Resampling.LANCZOS,
    )

    log.debug(f"⏱️ [QUALITY] resize: {(time.time() - t1) * 1000:.0f}ms")

    # 👇 قياس np.array
    t2 = time.time()

    rgb = np.array(analysis_img)

    log.debug(f"⏱️ [QUALITY] np.array: {(time.time() - t2) * 1000:.0f}ms")

    # 👇 قياس brightness
    t3 = time.time()

    gray = cv2.cvtColor(
        rgb,
        cv2.COLOR_RGB2GRAY,
    )

    # 4. Check brightness
    brightness = float(gray.mean())

    log.debug(f"⏱️ [QUALITY] brightness: {(time.time() - t3) * 1000:.0f}ms")

    metrics["brightness"] = round(brightness, 1)

    if brightness < DARK_BELOW:
        return _result(
            False,
            "too_dark",
            "Image is too dark. Please upload a brighter image.",
            metrics,
        )

    if brightness > BRIGHT_ABOVE:
        return _result(
            False,
            "too_bright",
            "Image is too bright. Please avoid strong lighting.",
            metrics,
        )

    # 👇 قياس blur
    t4 = time.time()

    # 5. Check blur
    blur_score = float(
        cv2.Laplacian(gray, cv2.CV_64F).var()
    )

    log.debug(f"⏱️ [QUALITY] blur: {(time.time() - t4) * 1000:.0f}ms")

    metrics["blur_score"] = round(blur_score, 1)

    if blur_score < BLUR_BELOW:
        return _result(
            False,
            "blurry",
            "Image is blurry. Please upload a clearer image.",
            metrics,
        )

    # 👇 قياس YuNet
    t5 = time.time()

    # 6. Check face detector
    faces, detector = _detect_faces(rgb)

    log.debug(f"⏱️ [QUALITY] yunet: {(time.time() - t5) * 1000:.0f}ms")

    metrics["face_detector"] = detector

    if detector == "yunet_unavailable":
        return _result(
            False,
            "face_detector_unavailable",
            "Face detection is currently unavailable. Please try again later.",
            metrics,
        )

    # 7. Count faces
    metrics["faces_found"] = len(faces)

    # No face
    if len(faces) == 0:
        return _result(
            False,
            "no_face",
            "No face detected. Please upload an image containing one face.",
            metrics,
        )

    # More than one face
    if len(faces) > 1:
        return _result(
            False,
            "multiple_faces",
            "Multiple faces detected. Please upload an image containing only one face.",
            metrics,
        )

    # 8. Check face size
    face_width, face_height = faces[0]

    image_area = gray.shape[0] * gray.shape[1]
    face_area = face_width * face_height

    face_area_ratio = face_area / image_area

    metrics["face_area_ratio"] = round(
        face_area_ratio, 3
    )

    if face_area_ratio < MIN_FACE_AREA_RATIO:
        return _result(
            False,
            "face_too_small",
            "Face is too small. Please move closer to the camera.",
            metrics,
        )

    # 9. Image passed all checks
    return _result(
        True,
        metrics=metrics,
    )