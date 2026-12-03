FROM python:3.12.12-slim-bookworm

WORKDIR /app
RUN groupadd --gid 10001 reporter \
    && useradd --uid 10001 --gid reporter --no-create-home reporter \
    && install -d -o reporter -g reporter /out
COPY logsum.py .
USER reporter
ENTRYPOINT ["python", "/app/logsum.py"]
