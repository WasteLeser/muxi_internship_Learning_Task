```bash
docker run    # 从镜像创建并启动一个容器
docker ps     # 看正在运行的容器
docker ps -a  # 看所有容器（包括已停止）
docker stop   # 停止（发 SIGTERM，10 秒后 SIGKILL）
docker start  # 重新启动一个已停止的容器
docker rm     # 删除容器
docker exec   # 在运行中的容器里执行命令
docker logs   # 看容器的输出（stdout/stderr）
```


```dockerfile
FROM alpine:3.20                 # 1. 以哪个镜像为底
ENV MUXI=MUXI                    # 2. 设环境变量
RUN apk add --no-cache curl      # 3. 构建时执行（装软件）
COPY app /app                    # 4. 把文件复制进去
WORKDIR /app                     # 5. 设置工作目录
CMD ["sh"]                       # 6. 容器启动时执行的默认命令
```

```bash
docker compose up -d      # 后台启动全部
docker compose ps         # 看状态
docker compose logs -f a  # 看 a 的日志
docker compose down       # 停止并删除（网络也删）
```


| 操作 | 命令 |
|---|---|
| 跑一个容器 | `docker run -d --name 名字 镜像` |
| 进去看看 | `docker exec -it 名字 sh` |
| 看日志 | `docker logs -f 名字` |
| 看进程 | `docker exec 名字 ps -ef` |
| 拷文件 | `docker cp 名字:/路径 ./本地` |
| 看端口 | `docker port 名字` |
| 看详情 | `docker inspect 名字` |
| 看镜像历史 | `docker history 镜像` |
| 导出镜像 | `docker save -o x.tar 镜像` |
| 导入镜像 | `docker load -i x.tar` |
| 起编排 | `docker compose up -d` / `down` |