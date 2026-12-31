"""Project-level views that belong to no single app."""

from django.contrib.auth.decorators import login_not_required
from django.http import HttpRequest, JsonResponse


@login_not_required
def healthz(_request: HttpRequest) -> JsonResponse:
    """Return application liveness status."""
    return JsonResponse({"status": "ok"})
