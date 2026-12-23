# Stage 1: Builder (Installs Python packages cleanly)
FROM python:3.12-slim AS builder
WORKDIR /build
COPY requirements.txt .
RUN python -m venv /opt/venv && \
    /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

# Stage 2: Runtime (Minimal Linux image + Non-root user)
FROM python:3.12-slim
WORKDIR /app

# Create a restricted Linux user so the container never runs as root
RUN useradd -m appuser

# Copy ONLY the finished virtual environment and app code
COPY --from=builder /opt/venv /opt/venv
COPY main.py .

ENV PATH="/opt/venv/bin:$PATH"
USER appuser

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
