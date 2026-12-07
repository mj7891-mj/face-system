from .face import face_delete, face_register, recognize, recognize_multi
from .pages import dashboard_page, index, person_page, record_page, recognize_page
from .person import person_delete, person_list, person_save
from .record import record_export, record_list
from .stats import stats

__all__ = [
    "dashboard_page",
    "face_delete",
    "face_register",
    "index",
    "person_delete",
    "person_list",
    "person_page",
    "person_save",
    "recognize",
    "recognize_multi",
    "recognize_page",
    "record_export",
    "record_list",
    "record_page",
    "stats",
]