#!/bin/sh
# Mục 4.1.2 – chạy trang tĩnh bằng image nginx có sẵn. Viết lệnh bên dưới.
# Script phải chạy được nhiều lần liên tiếp mà không lỗi.

docker rm -f web-static 2>/dev/null || true

docker run -d \
  --name web-static \
  -v "$(cd "$(dirname "$0")" && pwd)/site":/usr/share/nginx/html:ro \
  -p 8084:80 \
  --restart on-failure:3\
  nginx:1.27-alpine
