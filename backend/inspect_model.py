import sys
import torch

for name in ["skin_type_resnet50_final.pth", "skin_concerns_resnet50_updated.pth"]:
    path = f"upload_service/ai_model/weights/{name}"
    print("\n==========", name)
    obj = torch.load(path, map_location="cpu", weights_only=False)
    print("type:", type(obj).__name__)

    if isinstance(obj, dict):
        print("top keys:", list(obj.keys())[:15])
        # sometimes the weights are inside another key
        sd = obj
        for k in ("state_dict", "model_state_dict", "model"):
            if k in obj and isinstance(obj[k], dict):
                sd = obj[k]
                print("weights are inside:", k)
        # anything that is not weights (class names, image size ...)
        for k, v in obj.items():
            if not hasattr(v, "shape") and not isinstance(v, dict):
                print("  extra:", k, "=", str(v)[:200])
        # the last layer tells the number of classes
        for k, v in sd.items():
            if k.startswith("fc") or "classifier" in k or "head" in k:
                print("  layer:", k, tuple(v.shape))
    else:
        print(obj.fc if hasattr(obj, "fc") else obj)