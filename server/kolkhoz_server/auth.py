from __future__ import annotations

import uuid
from http import HTTPStatus

from .errors import ServerError


class StaticAuthVerifier:
    """Deterministic auth seam for HTTP and load tests."""

    def __init__(self, tokens: dict[str, str]) -> None:
        self.tokens = dict(tokens)

    def user_id(self, authorization: str | None) -> str | None:
        if authorization is None or not authorization.startswith("Bearer "):
            return None
        token = authorization.removeprefix("Bearer ").strip()
        if token not in self.tokens:
            raise ServerError(HTTPStatus.UNAUTHORIZED, "invalid auth token")
        return self.tokens[token]


class StagingAuthVerifier(StaticAuthVerifier):
    """Static smoke tokens plus deterministic UUID identities for load tests."""

    def user_id(self, authorization: str | None) -> str | None:
        if authorization is not None and authorization.startswith("Bearer staging:"):
            value = authorization.removeprefix("Bearer staging:").strip()
            try:
                parsed = uuid.UUID(value)
            except ValueError as error:
                raise ServerError(
                    HTTPStatus.UNAUTHORIZED, "invalid auth token"
                ) from error
            if str(parsed) != value.lower():
                raise ServerError(HTTPStatus.UNAUTHORIZED, "invalid auth token")
            return str(parsed)
        return super().user_id(authorization)
