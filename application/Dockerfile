FROM python:3.12-slim

LABEL maintainer="Dhinakaran S P"
LABEL description="AWS Three-Tier Employee Management App"

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

RUN useradd --create-home appuser

COPY --chown=appuser:appuser app.py .
COPY --chown=appuser:appuser templates/ templates/

RUN mkdir -p /app/instance && chown appuser:appuser /app/instance

USER appuser

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health')"

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "app:app"]