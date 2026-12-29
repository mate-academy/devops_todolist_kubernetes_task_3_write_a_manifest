from django.contrib import admin
from django.urls import include, path

from api.views import liveness, readiness

urlpatterns = [
    path("", include("lists.urls")),
    path("auth/", include("accounts.urls")),
    path("liveness/", liveness, name="liveness"),
    path("readiness/", readiness, name="readiness"),
    path("api/", include("api.urls")),
    path("api-auth/", include("rest_framework.urls")),
    path("admin/", admin.site.urls),
]
