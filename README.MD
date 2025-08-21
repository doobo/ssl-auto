## 启动容器
```
docker-compose up -d
```

## 1panel编排
```
services:
  certbot:
    build:
      context: /root/ssl_project/certbot
      dockerfile: Dockerfile
    container_name: certbot-server
    restart: always
    volumes:
      # 共享证书和验证目录
      - certbot_certs:/etc/letsencrypt
      - certbot_webroot:/var/www/certbot
      # 挂载 Docker socket 以便可以重载 Nginx
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      - DOMAINS=abc.com
      - EMAIL=info@abc.com
      - NGINX_CONTAINER_NAME=nginx-server
    networks:
      - 1panel-network

volumes:
  certbot_certs:
  certbot_webroot:

networks:
  1panel-network:
    external: true
```