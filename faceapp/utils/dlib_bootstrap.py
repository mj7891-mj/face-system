"""Windows 下 dlib 的模型加载兼容层。

dlib 在 Windows 上使用窄字符路径打开模型文件，一旦工程路径中包含中文
（例如 D:\\课程\\简易人脸识别\\simple-face），就会报：

    RuntimeError: Unable to open ...\\shape_predictor_68_face_landmarks.dat

这里在导入 face_recognition 之前，把 face_recognition_models 自带的四个
模型文件复制到纯 ASCII 目录（默认 %LOCALAPPDATA%\\simple-face-models），
并把模型路径函数替换为指向副本。对上层调用完全透明，face_recognition 的
接口不变。
"""

import os
import shutil

import face_recognition_models

_CACHE_DIR = os.path.join(
    os.environ.get("LOCALAPPDATA") or os.path.expanduser("~"),
    "simple-face-models",
)

_MODEL_FUNCTIONS = (
    "pose_predictor_model_location",
    "pose_predictor_five_point_model_location",
    "face_recognition_model_location",
    "cnn_face_detector_model_location",
)


def _is_ascii(path):
    return all(ord(ch) < 128 for ch in path)


def ascii_safe(path):
    """含非 ASCII 字符的模型路径复制到 ASCII 缓存目录后返回新路径。"""
    if _is_ascii(path):
        return path
    os.makedirs(_CACHE_DIR, exist_ok=True)
    target = os.path.join(_CACHE_DIR, os.path.basename(path))
    if not os.path.exists(target) or os.path.getsize(target) != os.path.getsize(path):
        shutil.copy2(path, target)
    return target


def patch():
    """把模型路径函数替换为 ASCII 安全版本（幂等）。"""
    for name in _MODEL_FUNCTIONS:
        original = getattr(face_recognition_models, name)
        if getattr(original, "_ascii_patched", False):
            continue
        setattr(face_recognition_models, name, _make_patch(original))


def _make_patch(original):
    def wrapper():
        return ascii_safe(original())

    wrapper._ascii_patched = True
    return wrapper


patch()