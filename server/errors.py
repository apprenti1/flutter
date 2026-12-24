"""Erreurs métier de l'API.

Toutes les erreurs ont la forme {"detail": "..."}. Un 403 porte en plus un code
machine (ROLE-10) pour que l'app affiche le bon message :
- "suspended"      : le compte est suspendu, il ne peut plus rien écrire ;
- "forbidden_role" : il faut être modérateur ou admin ;
- "not_owner"      : seul l'auteur peut faire cette action ;
- "not_participant": l'utilisateur ne fait pas partie de la conversation.
"""
from fastapi import HTTPException, Request
from fastapi.responses import JSONResponse


class ApiError(HTTPException):
    def __init__(self, status_code: int, detail: str, code: str | None = None):
        super().__init__(status_code=status_code, detail=detail)
        self.code = code


def not_found(what: str) -> ApiError:
    return ApiError(404, f"{what} introuvable")


def forbidden(detail: str, code: str) -> ApiError:
    return ApiError(403, detail, code)


async def http_error_handler(request: Request, error: HTTPException) -> JSONResponse:
    """Renvoie {"detail"} et, si l'erreur en a un, {"code"}."""
    body = {"detail": error.detail}
    code = getattr(error, "code", None)
    if code:
        body["code"] = code
    return JSONResponse(body, status_code=error.status_code, headers=getattr(error, "headers", None))
