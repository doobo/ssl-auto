#!/bin/sh

# 当脚本退出时，停止子进程
trap exit TERM

# --- Helper Functions ---
# 安全地重载 Nginx
reload_nginx() {
  echo "### 正在检查 Nginx 配置... ###"
  # 通过 docker exec 在 nginx 容器内执行配置测试
  if docker exec $NGINX_CONTAINER_NAME nginx -t; then
    echo "### Nginx 配置有效，正在重载... ###"
    docker exec $NGINX_CONTAINER_NAME nginx -s reload
  else
    echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
    echo "!! 错误：Nginx 配置测试失败，已跳过重载操作。 !!"
    echo "!! 请检查你的 Nginx 配置文件。                  !!"
    echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
  fi
}


# --- Main Logic ---
# 检查环境变量
if [ -z "$DOMAINS" ] || [ -z "$EMAIL" ] || [ -z "$NGINX_CONTAINER_NAME" ]; then
  echo "错误：环境变量 DOMAINS, EMAIL, 或 NGINX_CONTAINER_NAME 未设置。"
  exit 1
fi

echo "### 正在为域名申请证书: $DOMAINS ###"

# 将逗号分隔的域名转换为 certbot 的 -d 参数
domain_args=""
for domain in $(echo $DOMAINS | sed "s/,/ /g"); do
  domain_args="$domain_args -d $domain"
done

# 检查第一个域名的证书是否存在，以决定是否首次申请
first_domain=$(echo $DOMAINS | cut -d',' -f1)
cert_path="/etc/letsencrypt/live/$first_domain/fullchain.pem"

if [ ! -f "$cert_path" ]; then
  echo "### 证书不存在，正在进行首次申请... ###"
  
  # --staging 标志用于测试，避免达到 Let's Encrypt 的速率限制。
  # 成功后，请移除 --staging 标志以获取真实证书。
  certbot certonly --webroot --webroot-path=/var/www/certbot \
    --email $EMAIL \
    --agree-tos \
    --no-eff-email \
    --force-renewal \
    $domain_args #--staging
    
  # 检查申请是否成功
  if [ $? -ne 0 ]; then
    echo "错误：证书申请失败。"
    exit 1
  fi

  echo "### 首次证书申请成功。 ###"
  reload_nginx
else
  echo "### 证书已存在，跳过首次申请。 ###"
fi

# 启动定时续签循环
while :; do
  echo "### [$(date)] 正在执行证书续签检查... ###"
  certbot renew --quiet
  # 续签后，安全地重载 Nginx 以应用可能更新的证书
  reload_nginx
  echo "### [$(date)] 检查完成，将在 12 小时后再次检查。 ###"
  sleep 12h
done