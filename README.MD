## 启动容器
```
docker-compose up -d
-- 来强制重建 Certbot 容器
docker-compose up -d --force-recreate certbot
```

## 1panel编排
```
services:
  certbot:
    build:
      context: /home/ubuntu/ssl-auto/certbot
      dockerfile: Dockerfile
    container_name: certbot-server
    restart: unless-stopped
    volumes:
      # 共享证书和验证目录
      - /home/ubuntu/dnmp/services/nginx/ssl:/etc/letsencrypt
      - /home/ubuntu/dnmp/www:/var/www/certbot
      # 挂载 Docker socket 以便可以重载 Nginx
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      - DOMAINS=shopify-app.dntoptics.com
      - EMAIL=info@dntoptics.com
      - NGINX_CONTAINER_NAME=nginx
    networks:
      - 1panel-network

networks:
  1panel-network:
    external: true
```