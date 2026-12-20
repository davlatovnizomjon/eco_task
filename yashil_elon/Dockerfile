FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /srv
COPY pyproject.toml ./
RUN pip install --upgrade pip && pip install \
    "aiogram>=3.34,<4" "sqlalchemy[asyncio]>=2.0.30,<2.1" "asyncpg>=0.29" \
    "alembic>=1.13" "pydantic-settings>=2.3" "redis>=5.0" "openpyxl>=3.1"

COPY alembic.ini ./
COPY migrations ./migrations
COPY app ./app

RUN useradd --create-home bot && chown -R bot /srv
USER bot

CMD ["sh", "-c", "alembic upgrade head && python -m app.main"]
