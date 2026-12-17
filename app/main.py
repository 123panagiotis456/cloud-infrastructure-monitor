
from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

from app.metrics import get_system_metrics


BASE_DIR = Path(__file__).resolve().parent

app = FastAPI(title="Cloud Infrastructure Monitor")

app.mount(
    "/static",
    StaticFiles(directory=BASE_DIR / "static"),
    name="static"
)

templates = Jinja2Templates(
    directory=BASE_DIR / "templates"
)


@app.get("/", response_class=HTMLResponse)
def dashboard(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="index.html"
    )


@app.get("/health")
def health():
    return {
        "status": "healthy",
        "version": "2.0"
    }


@app.get("/metrics")
def metrics():
    return get_system_metrics()
