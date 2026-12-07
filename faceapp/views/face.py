import io
from collections import Counter

from django.conf import settings
from django.contrib.auth.decorators import login_required
from django.core.files.base import ContentFile
from django.views.decorators.http import require_http_methods

from ..models import FaceFeature, Person, RecognizeLog
from ..utils.face import (
    RESULT_MESSAGES,
    analyze,
    check_duplicate,
    match,
    register_feature,
    validate_upload,
)
from ..utils.response import fail, ok


@login_required
@require_http_methods(["POST"])
def face_register(request):
    person = Person.objects.filter(pk=request.POST.get("person_id")).first()
    if person is None:
        return fail("人员不存在")
    uploaded = request.FILES.get("image")
    error = validate_upload(uploaded)
    if error:
        return fail(error)
    raw = uploaded.read()
    analysis = analyze(io.BytesIO(raw))
    if analysis["result"] != "ok":
        return ok({"result": analysis["result"], "message": analysis["message"]})
    # 一个人脸只能对应一个人员：先查重，命中别人的底库就拒绝，不能把同一张脸录给两个人
    duplicate = check_duplicate(analysis["embedding"], exclude_person_id=person.id)
    if duplicate:
        other = duplicate["person"]
        return fail(
            f"这张人脸已经录入为「{other.name}」（编号 {other.code}），"
            f"一个人脸只能对应一个人员。如果确实是{person.name}本人，"
            f"请先删除 {other.code} 的人脸再录入。",
            data={"result": "duplicate", "conflict_code": other.code,
                  "conflict_name": other.name, "distance": round(duplicate["distance"], 4)},
        )
    feature, count, added = register_feature(
        person, analysis["embedding"], raw, uploaded.name
    )
    message = (
        f"{person.name} 的人脸录入成功（第 {count} 张模板）" if added
        else f"{person.name} 的这张模板已更新"
    )
    return ok({"result": "ok", "message": message,
               "face_id": feature.id, "templates": count})


@login_required
@require_http_methods(["POST"])
def face_delete(request, person_id):
    deleted, _ = FaceFeature.objects.filter(person_id=person_id).delete()
    if not deleted:
        return fail("该人员还没有录入人脸")
    return ok({"message": "已删除该人员的人脸特征"})


def _person_payload(person, result):
    """只有识别成功才返回人员信息，避免低相似度时暴露身份。"""
    if result != "success" or person is None:
        return None
    return {
        "id": person.id,
        "code": person.code,
        "name": person.name,
        "department": person.department,
    }


@login_required
@require_http_methods(["POST"])
def recognize(request):
    uploaded = request.FILES.get("image")
    error = validate_upload(uploaded)
    if error:
        return fail(error)
    raw = uploaded.read()
    analysis = analyze(io.BytesIO(raw), min_size=settings.FACE_RECOGNIZE_MIN_SIZE)
    # dry=1 是前端"自动重拍"的中间帧，只回结果不写记录，避免一次点击在记录里留三条
    dry = request.POST.get("dry") == "1"

    # ---------- 感知失败：无脸 / 多人 / 过小，也写记录 ----------
    if analysis["result"] != "ok":
        if dry:
            return ok({
                "result": analysis["result"],
                "message": analysis["message"],
                "person": None,
                "distance": None,
                "similarity": None,
                "log_id": None,
                "capture_url": None,
            })
        log = RecognizeLog(result=analysis["result"], operator=request.user)
        log.image.save("capture.jpg", ContentFile(raw), save=True)
        return ok({
            "result": analysis["result"],
            "message": analysis["message"],
            "person": None,
            "distance": None,
            "similarity": None,
            "log_id": log.id,
            "capture_url": log.image.url,
        })

    # ---------- 比对并判定 ----------
    matched = match(analysis["embedding"])
    distance = matched["distance"]
    if dry:
        return ok({
            "result": matched["result"],
            "message": RESULT_MESSAGES[matched["result"]],
            "person": _person_payload(matched["person"], matched["result"]),
            "distance": round(distance, 4) if distance is not None else None,
            "similarity": round(max(0.0, 1 - distance) * 100, 1) if distance is not None else None,
            "gap": round(matched["gap"], 4) if matched.get("gap") is not None else None,
            "log_id": None,
            "capture_url": None,
        })
    log = RecognizeLog(
        result=matched["result"],
        person=matched["person"],
        distance=distance,
        operator=request.user,
    )
    log.image.save("capture.jpg", ContentFile(raw), save=True)
    return ok({
        "result": matched["result"],
        "message": RESULT_MESSAGES[matched["result"]],
        "person": _person_payload(matched["person"], matched["result"]),
        "distance": round(distance, 4) if distance is not None else None,
        "similarity": round(max(0.0, 1 - distance) * 100, 1) if distance is not None else None,
        "gap": round(matched["gap"], 4) if matched.get("gap") is not None else None,
        "log_id": log.id,
        "capture_url": log.image.url,
    })


@login_required
@require_http_methods(["POST"])
def recognize_multi(request):
    """S1 多帧识别：连续三帧，按人员投票 + 最小距离选出最终结果。"""
    uploaded_files = request.FILES.getlist("images")[:3]
    if not uploaded_files:
        return fail("未接收到图片")
    candidates = []
    first_raw = None
    for uploaded in uploaded_files:
        raw = uploaded.read()
        if first_raw is None:
            first_raw = raw
        analysis = analyze(io.BytesIO(raw), min_size=settings.FACE_RECOGNIZE_MIN_SIZE)
        if analysis["result"] != "ok":
            continue
        matched = match(analysis["embedding"])
        candidates.append({"matched": matched, "raw": raw})
    if not candidates:
        log = RecognizeLog(result=RecognizeLog.RESULT_NO_FACE, operator=request.user)
        log.image.save("capture.jpg", ContentFile(first_raw), save=True)
        return ok({
            "result": "no_face",
            "message": RESULT_MESSAGES["no_face"],
            "person": None,
            "distance": None,
            "similarity": None,
            "log_id": log.id,
            "capture_url": log.image.url,
        })
    # 先按人员投票，再在胜出人员的结果里取距离最小的一帧
    votes = Counter(
        item["matched"]["person"].id
        for item in candidates
        if item["matched"]["person"] is not None
    )
    if votes:
        winner_id = votes.most_common(1)[0][0]
        same_person = [
            item for item in candidates
            if item["matched"]["person"] is not None
            and item["matched"]["person"].id == winner_id
        ]
        chosen = min(same_person, key=lambda item: item["matched"]["distance"])
    else:
        chosen = min(candidates, key=lambda item: item["matched"]["distance"])
    matched = chosen["matched"]
    log = RecognizeLog(
        result=matched["result"],
        person=matched["person"],
        distance=matched["distance"],
        operator=request.user,
    )
    log.image.save("capture.jpg", ContentFile(chosen["raw"]), save=True)
    distance = matched["distance"]
    return ok({
        "result": matched["result"],
        "message": RESULT_MESSAGES[matched["result"]],
        "person": _person_payload(matched["person"], matched["result"]),
        "distance": round(distance, 4) if distance is not None else None,
        "similarity": round(max(0.0, 1 - distance) * 100, 1) if distance is not None else None,
        "gap": round(matched["gap"], 4) if matched.get("gap") is not None else None,
        "log_id": log.id,
        "capture_url": log.image.url,
    })