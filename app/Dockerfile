FROM python:3.12-slim
WORKDIR /app
COPY logsum.py .
RUN useradd --system --uid 1000 appuser \
    && mkdir /out \
    && chown appuser:appuser /out
USER appuser
ENTRYPOINT ["python", "logsum.py"]
