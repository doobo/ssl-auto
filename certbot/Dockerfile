# 使用官方 certbot 镜像作为基础
FROM certbot/certbot

# 安装 Docker CLI，以便此容器能与 Docker 守护进程通信
# 这是在证书续订后重载 Nginx 容器所必需的。
USER root
RUN apk add --no-cache docker-cli

# 将我们的自定义入口脚本复制到镜像中
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

# 使脚本可执行
RUN chmod +x /usr/local/bin/entrypoint.sh

# 设置容器的入口点
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
