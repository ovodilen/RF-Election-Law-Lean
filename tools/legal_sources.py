"""Approved providers for legal-text source URLs.

The official publication portal remains the authoritative publication locator.
ConsultantPlus and GARANT are approved legal-text/reference providers.
"""
from urllib.parse import urlparse

OFFICIAL_PUBLICATION_HOSTS = frozenset({
    "pravo.gov.ru",
    "publication.pravo.gov.ru",
})
CONSULTANT_HOSTS = frozenset({
    "consultant.ru",
    "www.consultant.ru",
    "storage.consultant.ru",
})
GARANT_HOSTS = frozenset({
    "base.garant.ru",
    "www.garant.ru",
})
APPROVED_LEGAL_SOURCE_HOSTS = (
    OFFICIAL_PUBLICATION_HOSTS | CONSULTANT_HOSTS | GARANT_HOSTS
)


def is_permitted_legal_source_url(value: str) -> bool:
    if not isinstance(value, str):
        return False
    try:
        parsed = urlparse(value)
        port = parsed.port
    except ValueError:
        return False
    return (
        parsed.scheme == "https"
        and parsed.hostname in APPROVED_LEGAL_SOURCE_HOSTS
        and port in (None, 443)
        and parsed.username is None
        and parsed.password is None
    )


def legal_source_provider(value: str) -> str | None:
    try:
        host = urlparse(value).hostname
    except (TypeError, ValueError):
        return None
    if host in OFFICIAL_PUBLICATION_HOSTS:
        return "pravo.gov.ru"
    if host in CONSULTANT_HOSTS:
        return "consultant.ru"
    if host in GARANT_HOSTS:
        return "garant.ru"
    return None
