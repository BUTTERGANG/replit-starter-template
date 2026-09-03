"""Shared API proxy client — consistent across all BU-TTERGANG apps.

Pattern from Earl's Auction House, shoe price tracker, Thrift Lens.
Reads PROXY_API_URL + PROXY_API_TOKEN from environ/Secrets.
"""

import os
import httpx
from typing import Any

PROXY_API_URL = os.environ.get("PROXY_API_URL", "")
PROXY_API_TOKEN = os.environ.get("PROXY_API_TOKEN", "")


class ProxyClient:
    """Thin wrapper around httpx for cross-app API calls."""

    def __init__(self, base_url: str = "", token: str = ""):
        self.base_url = base_url or PROXY_API_URL
        self.token = token or PROXY_API_TOKEN

        if not self.base_url:
            import warnings
            warnings.warn("PROXY_API_URL not set — proxy calls will fail")

        self._client = httpx.AsyncClient(
            base_url=self.base_url,
            headers={
                "Authorization": f"Bearer {self.token}",
                "Content-Type": "application/json",
            },
            timeout=30.0,
        )

    async def get(self, path: str, **kwargs) -> Any:
        resp = await self._client.get(path, **kwargs)
        resp.raise_for_status()
        return resp.json()

    async def post(self, path: str, **kwargs) -> Any:
        resp = await self._client.post(path, **kwargs)
        resp.raise_for_status()
        return resp.json()

    async def close(self):
        await self._client.aclose()

    # Context manager support
    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        await self.close()


# Module-level singleton for simple cases
proxy = ProxyClient()