"""Example service demonstrating read-through cache usage.

Do not cache /health, /service/health, or auth validation POSTs — those must stay fresh.
"""

from __future__ import annotations

from datetime import datetime, timezone

from core.cache import read_cache
from core.cache.cache_config import example_cache_ttl_seconds

_EXAMPLE_CACHE_KEY = "example:demo:v1"


def _load_demo_payload() -> dict[str, object]:
    return {
        "message": "wf_template cached demo",
        "revision": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
    }


def get_cached_demo_payload() -> dict[str, object]:
    payload = read_cache.get_or_load(
        _EXAMPLE_CACHE_KEY,
        ttl_seconds=example_cache_ttl_seconds(),
        loader=_load_demo_payload,
    )
    return {
        **payload,
        "cache_enabled": read_cache.is_enabled(),
    }
