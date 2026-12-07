"""人脸检测、特征提取与 1:N 比对。所有识别相关的代码都集中在本文件。"""

import os

import numpy as np

from . import dlib_bootstrap  # noqa: F401  必须在 face_recognition 之前导入（Windows 中文路径兼容）

import face_recognition  # noqa: E402
from PIL import Image, ImageOps  # noqa: E402
from django.conf import settings  # noqa: E402
from django.core.files.base import ContentFile  # noqa: E402

from ..models import FaceFeature, Person  # noqa: E402

# 六种结果的统一提示语，视图和前端都以这里为准
RESULT_MESSAGES = {
    "success": "识别成功",
    "low": "相似度偏低，请调整姿态后重试",
    "unmatched": "数据库中未查询到该人员",
    "no_face": "未检测到人脸，请正对摄像头",
    "multi_face": "检测到多张人脸，请保证画面中只有一人",
    "too_small": "人脸过小，请靠近摄像头",
}


# 检测用的缩放档位 + 上采样次数：越靠前越常用，命中即返回。
# 800 覆盖日常距离；1280 对应摄像头 720p 原生画面；480/320 配上采样专门救
# "脸占满画面"的特写和站得稍远的小脸；最后 1280 再上采样一次兜底。
DETECT_STEPS = ((800, 0), (1280, 0), (480, 1), (320, 1), (1280, 1))


def _detect(image):
    """多尺度人脸检测，返回 (locations, rgb)。

    HOG 检测器只认"正面 + 尺寸够大"的脸：脸占画面绝大部分的特写会漏，
    几十像素的远景脸也会漏。这里按 DETECT_STEPS 逐级换缩放和上采样，
    命中即返回，保证人只要在画面里就有机会被找到。
    """
    for side, upsample in DETECT_STEPS:
        scaled = image.copy()
        scaled.thumbnail((side, side))
        rgb = np.array(scaled)
        locations = face_recognition.face_locations(
            rgb, number_of_times_to_upsample=upsample, model="hog"
        )
        if locations:
            return locations, rgb
    return [], None


def validate_upload(uploaded):
    """上传文件的基本校验，返回错误信息或 None。"""
    if uploaded is None:
        return "未接收到图片"
    if uploaded.size > settings.FACE_MAX_UPLOAD_MB * 1024 * 1024:
        return f"图片不能超过 {settings.FACE_MAX_UPLOAD_MB}MB"
    name = (uploaded.name or "").lower()
    if not name.endswith((".jpg", ".jpeg", ".png")):
        return "仅支持 JPG / PNG 格式图片"
    return None


def analyze(file_obj, min_size=None):
    """检测 + 质量校验 + 特征提取。

    返回字典：
        result      ok / no_face / multi_face / too_small
        message     给用户看的提示
        embedding   128 维特征（仅 ok 时存在）
        box         人脸框 [left, top, right, bottom]
        size        人脸短边像素

    min_size 默认取 settings.FACE_MIN_SIZE（录入用），识别时传更小的
    settings.FACE_RECOGNIZE_MIN_SIZE —— 站在镜头前不用把脸凑到最近。
    """
    limit = settings.FACE_MIN_SIZE if min_size is None else min_size
    image = ImageOps.exif_transpose(Image.open(file_obj)).convert("RGB")
    locations, rgb = _detect(image)      # 多尺度检测，兼顾特写与远景
    if not locations:
        return {"result": "no_face", "message": RESULT_MESSAGES["no_face"]}
    if len(locations) > 1:
        return {"result": "multi_face", "message": RESULT_MESSAGES["multi_face"]}
    top, right, bottom, left = locations[0]
    size = min(right - left, bottom - top)
    if size < limit:
        return {
            "result": "too_small",
            "message": RESULT_MESSAGES["too_small"],
            "size": size,
        }
    encodings = face_recognition.face_encodings(
        rgb, known_face_locations=[locations[0]], num_jitters=1
    )
    if not encodings:
        return {"result": "no_face", "message": RESULT_MESSAGES["no_face"]}
    return {
        "result": "ok",
        "message": "人脸特征提取成功",
        "embedding": encodings[0].tolist(),
        "box": [left, top, right, bottom],
        "size": size,
    }


def register_feature(person, embedding, raw, filename):
    """把一张人脸特征存进底库，返回 (feature, 该人当前模板数, 是否新增)。

    规则：
    - 和自己已有模板几乎一样（同角度重拍）→ 只刷新那一张，不重复占坑
    - 超过 FACE_MAX_TEMPLATES 张 → 挤掉最旧的一张
    - 不同角度/光线 → 新增一张，识别时按"每人取最小距离"生效
    """
    existing = list(FaceFeature.objects.filter(person=person))
    vector = np.array(embedding, dtype=np.float64)
    for item in existing:
        distance = float(
            face_recognition.face_distance(
                [np.array(item.embedding, dtype=np.float64)], vector
            )[0]
        )
        if distance < settings.FACE_SAME_TEMPLATE_THRESHOLD:
            _drop_image(item)
            item.embedding = embedding
            item.image.save(filename, ContentFile(raw), save=True)
            return item, len(existing), False
    if len(existing) >= settings.FACE_MAX_TEMPLATES:
        oldest = min(existing, key=lambda item: item.created_at)
        _drop_image(oldest)
        oldest.delete()
    feature = FaceFeature(person=person, embedding=embedding)
    feature.image.save(filename, ContentFile(raw), save=True)
    return feature, FaceFeature.objects.filter(person=person).count(), True


def _drop_image(feature):
    """删掉旧模板对应的照片文件，避免 media 里堆一堆没人用的图。"""
    if not feature.image:
        return
    path = feature.image.path
    if os.path.exists(path):
        try:
            os.remove(path)
        except OSError:
            pass


def _per_person_best(features, embedding):
    """把"每张模板一个距离"收敛成"每个人一个距离"，取最小值。

    一个人录了正面/侧面/不同光线多张模板时，只要有一张对得上就算对得上，
    这是让侧脸、抬头低头也能认出来的关键。
    """
    matrix = np.array([item.embedding for item in features], dtype=np.float64)
    distances = face_recognition.face_distance(
        matrix, np.array(embedding, dtype=np.float64)
    )
    best = {}
    for feature, distance in zip(features, distances):
        pid = feature.person_id
        value = float(distance)
        if pid not in best or value < best[pid][0]:
            best[pid] = (value, feature.person)
    return sorted(best.values(), key=lambda item: item[0])


def check_duplicate(embedding, exclude_person_id=None):
    """录入前查重：这张脸是否已经绑定到别的在册人员。

    一个人脸只能对应一个名字，所以录入新特征前必须确认底库里没有同一张脸。
    返回 {"person": Person, "distance": float} 表示冲突，返回 None 表示可以录入。
    """
    features = list(
        FaceFeature.objects.filter(person__status=Person.STATUS_ACTIVE)
        .exclude(person_id=exclude_person_id)
        .select_related("person")
    )
    if not features:
        return None
    ranked = _per_person_best(features, embedding)
    distance, person = ranked[0]
    if distance <= settings.FACE_DUPLICATE_THRESHOLD:
        return {"person": person, "distance": distance}
    return None


def match(embedding):
    """与在册人员的人脸特征做 1:N 比对，返回最小距离的候选与判定。

    判定分三层：距离够近（FACE_MATCH_THRESHOLD）且明显领先第二名（FACE_MIN_GAP）
    才算成功；略远一点的判"相似度偏低"；再远就是不认识。
    """
    features = list(
        FaceFeature.objects.filter(person__status=Person.STATUS_ACTIVE)
        .select_related("person")
    )
    if not features:
        # 底库为空，任何识别都只能判定为未查询到
        return {"result": "unmatched", "person": None, "distance": None}
    ranked = _per_person_best(features, embedding)
    distance, person = ranked[0]
    gap = ranked[1][0] - distance if len(ranked) > 1 else None
    clear_winner = gap is None or gap >= settings.FACE_MIN_GAP
    if distance <= settings.FACE_MATCH_THRESHOLD and clear_winner:
        result = "success"
    elif distance <= settings.FACE_LOW_THRESHOLD:
        result = "low"      # 包括"找到了但和第二名太像"的情况，交给用户确认
    else:
        result = "unmatched"
        person = None       # 距离过远时不暴露候选身份
    return {"result": result, "person": person, "distance": distance, "gap": gap}