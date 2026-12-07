from django.contrib.auth.decorators import login_required
from django.db.models import Count, Max
from django.shortcuts import redirect, render

from ..models import FaceFeature, Person


@login_required
def index(request):
    return redirect("recognize_page")


@login_required
def recognize_page(request):
    return render(request, "recognize.html")


@login_required
def person_page(request):
    """人员页：表格由 JS 异步拉取，顶部概览条用 Django 模板直接渲染，
    用来演示模板中的变量、过滤器、标签和自定义标签。"""
    people = list(
        Person.objects.annotate(face_count=Count("faces")).order_by("code")
    )
    total = len(people)
    enrolled = sum(1 for item in people if item.face_count)
    context = {
        "people": people,
        "total": total,
        "enrolled": enrolled,
        "coverage": round(enrolled / total * 100, 1) if total else 0.0,
        "latest_time": FaceFeature.objects.aggregate(last=Max("created_at"))["last"],
    }
    return render(request, "persons.html", context)


@login_required
def record_page(request):
    return render(request, "records.html")


@login_required
def dashboard_page(request):
    return render(request, "dashboard.html")