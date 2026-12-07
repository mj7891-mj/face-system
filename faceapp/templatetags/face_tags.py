from django import template
from django.template.loader import render_to_string

register = template.Library()


@register.simple_tag
def person_badge(person):
    """把一个人员的状态徽标渲染成一段 HTML。

    具体长什么样写在 faceapp/_person_badge.html 里，改样式不用动 Python。
    """
    return render_to_string("faceapp/_person_badge.html", {"person": person})


@register.filter
def face_state(person):
    """在模板里直接用 {{ person|face_state }} 得到"已录入 / 未录入"。"""
    return "已录入" if getattr(person, "face_count", 0) else "未录入"