FROM python:3.8-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1

# Build context is the repo root; the Django project lives in src/
COPY src/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src/ .

EXPOSE 8000

# Run database migrations and start the Django application
CMD ["sh", "-c", "python manage.py migrate && python manage.py runserver 0.0.0.0:8000"]
