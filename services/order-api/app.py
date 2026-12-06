import os
import json
import asyncio
import urllib.request
import urllib.error
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

app = FastAPI()
PRICING_URL = os.getenv("PRICING_URL", "http://pricing-engine.perf-lab.svc.cluster.local:8080")


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.post("/order")
async def create_order(request: Request):
    payload = await request.json()
    try:
        def fetch_pricing():
            req = urllib.request.Request(
                f"{PRICING_URL}/price",
                headers={"Content-Type": "application/json"},
                method="GET",
            )
            with urllib.request.urlopen(req, timeout=5.0) as response:
                return response.read().decode("utf-8")

        pricing = await asyncio.to_thread(fetch_pricing)
    except urllib.error.HTTPError as error:
        return JSONResponse(
            status_code=502,
            content={"status": "error", "reason": "pricing_engine_error", "upstream_status": error.code},
        )
    except (urllib.error.URLError, TimeoutError):
        return JSONResponse(
            status_code=503,
            content={"status": "error", "reason": "pricing_engine_unavailable"},
        )

    pricing_json = json.loads(pricing)
    return {
        "status": "accepted",
        "order": payload,
        "pricing": pricing_json,
    }
