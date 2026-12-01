ARG PYTHON_VERSION=3.8

FROM python:${PYTHON_VERSION} as build

WORKDIR /app
COPY . .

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
    pip install -r src/requirements.txt

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "python src/manage.py migrate && python src/manage.py runserver 0.0.0.0:8080"]