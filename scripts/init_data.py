"""初始化管理员、演示账号与 10 名人员。运行：python scripts/init_data.py"""
import os
import sys

import django

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, BASE_DIR)
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "simpleface.settings")
django.setup()

from django.contrib.auth.models import User          # noqa: E402
from faceapp.models import Person                    # noqa: E402

PEOPLE = [
    ("P001", "王俊杰", "市场部"),
    ("P002", "吴彦祖", "技术部"),
    ("P003", "谢道驰", "人事部"),
    ("P004", "王刚", "财务部"),
]


# 超级管理员账号（可登录业务页面，也可登录 /admin/ 后台）
SUPERUSER_NAME = "第五个季节"
SUPERUSER_PASSWORD = "9178666"


def ensure_superuser():
    """保证存在唯一超级管理员：第五个季节 / 9178666。

    首次从旧版 admin 账号升级时，直接把账号改名并重置密码，
    这样既不会多出一个 admin，历史记录里的操作人也不会断链。
    """
    target = User.objects.filter(username=SUPERUSER_NAME).first()
    legacy = User.objects.filter(username="admin").first()
    if target is None and legacy is not None:
        target = legacy
        target.username = SUPERUSER_NAME
        target.is_staff = True
        target.is_superuser = True
        target.set_password(SUPERUSER_PASSWORD)
        target.save()
        print(f"管理员账号已由 admin 更名为：{SUPERUSER_NAME} / {SUPERUSER_PASSWORD}")
        return
    if target is None:
        User.objects.create_superuser(SUPERUSER_NAME, "", SUPERUSER_PASSWORD)
        print(f"已创建管理员：{SUPERUSER_NAME} / {SUPERUSER_PASSWORD}")
        return
    target.is_staff = True
    target.is_superuser = True
    target.set_password(SUPERUSER_PASSWORD)
    target.save()
    print(f"管理员密码已重置：{SUPERUSER_NAME} / {SUPERUSER_PASSWORD}")


def main():
    ensure_superuser()
    if not User.objects.filter(username="demo").exists():
        User.objects.create_user("demo", "", "demo123456")
        print("已创建演示账号：demo / demo123456")
    for code, name, department in PEOPLE:
        Person.objects.get_or_create(
            code=code, defaults={"name": name, "department": department}
        )
    print(f"人员初始化完成，共 {Person.objects.count()} 人")


if __name__ == "__main__":
    main()