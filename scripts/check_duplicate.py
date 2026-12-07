"""底库查重：把现有所有人脸特征两两比一遍，找出"同一张脸挂了两个名字"的情况。

用法：
    python scripts/check_duplicate.py
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "simpleface.settings")

import django  # noqa: E402

django.setup()

from django.conf import settings  # noqa: E402

from faceapp.models import FaceFeature  # noqa: E402


def main():
    features = list(
        FaceFeature.objects.filter(person__status="active").select_related("person")
    )
    print(f"当前底库共 {len(features)} 条人脸特征，查重阈值 {settings.FACE_DUPLICATE_THRESHOLD}")
    if len(features) < 2:
        print("不足 2 条，无需查重")
        return 0

    matrix = np.array([item.embedding for item in features], dtype=np.float64)
    conflicts = []
    for i in range(len(features)):
        for j in range(i + 1, len(features)):
            distance = float(np.linalg.norm(matrix[i] - matrix[j]))
            a, b = features[i].person, features[j].person
            flag = ""
            if a.id == b.id:
                flag = "（同一人的多条特征）"
            elif distance <= settings.FACE_DUPLICATE_THRESHOLD:
                flag = "  <== 冲突：同一张脸绑了两个名字"
                conflicts.append((a, b, distance))
            print(f"{a.code} {a.name}  <->  {b.code} {b.name}  距离 {distance:.4f}{flag}")

    if conflicts:
        print(f"\n发现 {len(conflicts)} 组冲突，请删除其中一条后重新录入")
        return 1
    print("\n没有发现冲突，每个人脸只对应一个人员")
    return 0


if __name__ == "__main__":
    sys.exit(main())