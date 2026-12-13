FROM python:3.11-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg nodejs curl ca-certificates unzip && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://github.com/denoland/deno/releases/latest/download/deno-x86_64-unknown-linux-gnu.zip -o /tmp/deno.zip && unzip -q /tmp/deno.zip -d /usr/local/bin && chmod +x /usr/local/bin/deno && rm -f /tmp/deno.zip || true
RUN curl -fsSL https://github.com/jim60105/bgutil-ytdlp-pot-provider-rs/releases/latest/download/bgutil-pot-linux-x86_64 -o /usr/local/bin/bgutil-pot && chmod +x /usr/local/bin/bgutil-pot || true
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir -U "yt-dlp[default]"
COPY . .
ENV PORT=10000
EXPOSE 10000
CMD ["sh", "-c", "if [ -x /usr/local/bin/bgutil-pot ]; then /usr/local/bin/bgutil-pot server --host 127.0.0.1 --port 4416 >/tmp/bgutil-pot.log 2>&1 & fi; exec uvicorn app:app --host 0.0.0.0 --port ${PORT:-10000}"]
