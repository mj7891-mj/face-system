"""用当前检测/编码流程重新计算底库特征。

换了检测尺度（模型不变）之后，同一张照片算出来的特征会有零点几的微小漂移，
统一重算一遍，底库里所有模板和"现场拍摄"就处在同一条基准线上。

用法：
    python scripts/reencode_templates.py
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "simpleface.settings")

import django  # noqa: E402

django.setup()

from faceapp.models import FaceFeature  # noqa: E402
from faceapp.utils.face import analyze  # noqa: E402


def main():
    features = list(FaceFeature.objects.select_related("person"))
    if not features:
        print("底库为空，无需处理")
        return 0
    for feature in features:
        path = feature.image.path
        if not os.path.exists(path):
            print(f"跳过 {feature.person.code}：照片文件不存在 {path}")
            continue
        with open(path, "rb") as fh:
            analysis = analyze(fh)
        if analysis["result"] != "ok":
            print(f"跳过 {feature.person.code}：{analysis['result']} / {analysis['message']}")
            continue
        feature.embedding = analysis["embedding"]
        feature.save(update_fields=["embedding"])
        print(f"已重算 {feature.person.code} {feature.person.name}（人脸 {analysis['size']}px）")
    print("完成")
    return 0


if __name__ == "__main__":
    sys.exit(main())