# syntax=docker/dockerfile:1
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/cache/hf \
    TRANSFORMERS_CACHE=/cache/hf \
    HF_HUB_CACHE=/cache/hf/hub \
    SENTENCE_TRANSFORMERS_HOME=/cache/hf \
    NLTK_DATA=/usr/share/nltk_data

WORKDIR /app

# JDK untuk javac/java (JUnit runner) + runtime deps torch/mysqlclient
RUN apt-get update && apt-get install -y --no-install-recommends \
    default-jdk-headless \
    libgomp1 \
    default-libmysqlclient-dev \
    gcc \
    pkg-config \
    ca-certificates \
  && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
# Torch CPU-only agar image tidak menarik CUDA wheels (hemat beberapa GB)
RUN python -m pip install --upgrade pip \
  && pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu \
  && grep -vE '^(torch)\s*$' requirements.txt > /tmp/requirements.notorch.txt \
  && pip install --no-cache-dir -r /tmp/requirements.notorch.txt \
  && pip install --no-cache-dir gunicorn

# NLTK data yang dipakai generate_grade (word_tokenize)
RUN python -m nltk.downloader -d /usr/share/nltk_data punkt punkt_tab

COPY . .

RUN mkdir -p /app/java_files/test_cases /cache/hf

EXPOSE 8000

# ponytail: worker=1 karena model ML dimuat di memori; naikkan kalau RAM cukup.
CMD ["gunicorn", "onlinecompiler.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "1", "--threads", "2", "--timeout", "300"]
