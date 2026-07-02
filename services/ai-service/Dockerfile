FROM nvidia/cuda:11.4.3-runtime-ubuntu20.04
RUN apt-get update && apt-get install -y python3.10 python3-pip ffmpeg libgl1 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt
COPY src/ ./src/
COPY conf/ ./conf/
COPY weights/ ./weights/
EXPOSE 8085
CMD ["gunicorn", "-w", "2", "-b", "0.0.0.0:8085", "src.app:create_app()"]
