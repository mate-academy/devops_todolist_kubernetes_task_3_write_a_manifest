ARG PYTHON_VERSION=3.8

FROM python:${PYTHON_VERSION} as build

WORKDIR /app
COPY src/ .

FROM python:${PYTHON_VERSION} as run

WORKDIR /app
ENV PYTHONUNBUFFERED=1
ENV ENGINE="django.db.backends.sqlite3"
ENV NAME="default"
ENV USER="default"
ENV PASSWORD="default"
ENV HOST="default"
ENV PORT="3306"

COPY --from=build /app .

RUN pip install --upgrade pip && \
    pip install -r requirements.txt

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "python manage.py migrate && python manage.py runserver 0.0.0.0:8080"]