FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY src/ /app/src/
COPY web/ /app/web/

RUN chmod +x /app/web/init_db.sh

ENV PORT=8765
ENV PYTHONUNBUFFERED=1
EXPOSE 8765

CMD ["/app/web/init_db.sh"]
