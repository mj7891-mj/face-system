"""
Django settings for simpleface project.

简易人脸识别系统：单进程 Django，五个页面 + 一条识别主线。
数据库账号密码、阈值全部走环境变量，不写死在视图里。
"""

import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = os.environ.get(
    "DJANGO_SECRET_KEY",
    "django-insecure-simple-face-demo-key-change-me-in-production",
)

DEBUG = os.environ.get("DJANGO_DEBUG", "1") == "1"

ALLOWED_HOSTS = ["127.0.0.1", "localhost"]

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "faceapp",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "simpleface.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.debug",
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "simpleface.wsgi.application"

# ---------- 数据库：MySQL 8，账号密码全部走环境变量 ----------
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.mysql",
        "NAME": os.environ.get("DB_NAME", "simple_face"),
        "USER": os.environ.get("DB_USER", "root"),
        "PASSWORD": os.environ.get("DB_PASSWORD", "zhouyi20060704"),
        "HOST": os.environ.get("DB_HOST", "127.0.0.1"),
        "PORT": os.environ.get("DB_PORT", "3306"),
        "OPTIONS": {"charset": "utf8mb4"},
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "zh-hans"
TIME_ZONE = "Asia/Shanghai"
USE_I18N = True
USE_TZ = False          # 课程项目简化时间处理，统一使用本地时间

STATIC_URL = "/static/"
MEDIA_URL = "/media/"
MEDIA_ROOT = BASE_DIR / "media"
STATICFILES_DIRS = []

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

LOGIN_URL = "/login/"
LOGIN_REDIRECT_URL = "/recognize/"
LOGOUT_REDIRECT_URL = "/login/"

# ---------- 人脸识别参数，全部集中在这里，禁止散落在视图里 ----------
FACE_MATCH_THRESHOLD = float(os.environ.get("FACE_MATCH_THRESHOLD", 0.48))
FACE_LOW_THRESHOLD = float(os.environ.get("FACE_LOW_THRESHOLD", 0.58))
# 判定成功时，第一名还要比第二个人领先多少，避免两个长相差不多的同事被认混
FACE_MIN_GAP = float(os.environ.get("FACE_MIN_GAP", 0.06))
FACE_MIN_SIZE = int(os.environ.get("FACE_MIN_SIZE", 80))
# 识别阶段不要求脸凑得很近，小一点也先试，判定交给距离阈值
FACE_RECOGNIZE_MIN_SIZE = int(os.environ.get("FACE_RECOGNIZE_MIN_SIZE", 55))
FACE_MAX_UPLOAD_MB = int(os.environ.get("FACE_MAX_UPLOAD_MB", 5))
# 录入查重阈值：新录入的人脸与底库里其他人脸距离小于该值，判定为"同一个人"，拒绝入库
FACE_DUPLICATE_THRESHOLD = float(os.environ.get("FACE_DUPLICATE_THRESHOLD", 0.55))
# 每人最多保留几张模板（多角度多模板，明显提升正面以外角度的识别率）
FACE_MAX_TEMPLATES = int(os.environ.get("FACE_MAX_TEMPLATES", 3))
# 和自己已有模板距离小于该值，认为是同一个角度，不再重复存，只刷新那一张
FACE_SAME_TEMPLATE_THRESHOLD = float(os.environ.get("FACE_SAME_TEMPLATE_THRESHOLD", 0.20))