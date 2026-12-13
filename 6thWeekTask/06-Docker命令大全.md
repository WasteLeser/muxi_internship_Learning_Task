# Docker 命令大全（带示例）

> 前提：你已经在 WSL 里能用 `docker`（Docker Desktop 的集成，或 Linux 版 docker-ce）。
> 速查顺序：先看第 1 节概念 → 用到哪类查哪节 → 最后看第 10 节报错对照。

---

## 1. 先建立对照（不然命令记不住）

| 概念 | 类比 | 关键点 |
|---|---|---|
| 镜像 image | 预制菜 / 安装光盘 | **只读**，由一层层 layer 叠成，第 1 层是 scratch（0 字节） |
| 容器 container | 端上桌的那份菜 / 运行中的光盘 | 镜像层 + 一个**可写层**；删容器可写层就没了 |
| 层 layer | 千层饼 | 每条 RUN/COPY/ADD 加一层；`--squash` 才合并 |
| 仓库 registry | 应用商店 | `docker.io` 是官方；国内改镜像加速（见 8.3） |
| 卷 volume | 外接硬盘 | 删容器数据还在；`-v` 也可是**直接挂宿主目录** |
| 网络 network | 局域网 | 默认 bridge；同网络内容器可用**容器名**互访 |
| Dockerfile | 菜谱 | `FROM/RUN/COPY/ENV/CMD/ENTRYPOINT/EXPOSE/WORKDIR/USER/VOLUME` |
| compose | 一桌菜的点菜单 | YAML 描述"哪些容器、什么网络、什么卷" |
| `/var/run/docker.sock` | 遥控器 | 能控制整台 Docker 引擎，**等于 root**（CTF 关键） |

**一句话**：`docker` 是客户端，Docker 引擎是后端 daemon；客户端通过 socket 发 HTTP 请求。

---

## 2. 镜像命令

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker build` | 按 Dockerfile 构建 | `docker build -t myapp:1.0 .` |
| `docker images` | 列本地镜像 | `docker images` / `docker images -a` |
| `docker pull` | 拉镜像 | `docker pull nginx:1.27` |
| `docker push` | 推镜像 | `docker push me/app:1.0` |
| `docker tag` | 打标签（同 ID 多名字） | `docker tag <id> local/app:c` |
| `docker rmi` | 删镜像 | `docker rmi -f nginx:1.27` |
| `docker save` | 镜像→tar 文件 | `docker save -o app.tar myapp:1.0` |
| `docker load` | tar 文件→镜像 | `docker load -i app.tar` |
| `docker import` | 文件系统快照→镜像 | `docker import rootfs.tar myimg:1` |
| `docker export` | 容器文件系统→tar | `docker export -o c.tar <容器>` |
| `docker history` | 看镜像每层做了什么 | `docker history myapp:1.0 --no-trunc` |
| `docker inspect` | 看镜像元数据 | `docker inspect nginx:1.27` |
| `docker commit` | 容器当前状态→新镜像 | `docker commit <容器> me/snap:1` |
| `docker prune` | 清理无用镜像 | `docker image prune -a` |
| `docker search` | 搜 Docker Hub | `docker search nginx` |
| `docker manifest` | 看多架构清单 | `docker manifest inspect nginx` |

> **save vs export**：`save` 保留镜像血缘（能 `load` 回来继续跑）；`export` 只是文件系统快照（丢历史，只能 `import`）。

---

## 3. 容器命令

### 3.1 run 全参数（最常用一张表）

| 参数 | 作用 | 示例 |
|---|---|---|
| `-d` | 后台运行 | `docker run -d nginx` |
| `-it` | 交互 + 伪终端 | `docker run -it ubuntu bash` |
| `--rm` | 退出即删 | `docker run --rm hello-world` |
| `--name` | 起名 | `--name web` |
| `-p 宿主:容器` | 端口映射 | `-p 8080:80` |
| `-v 宿主:容器` | 挂目录 | `-v /data:/app/data` |
| `-v /:/host` | 挂整台宿主（危险/CTF） | `-v /:/host` |
| `-e KEY=VAL` | 环境变量 | `-e MUXI=MUXI` |
| `-w /dir` | 工作目录 | `-w /app` |
| `-u uid` | 指定用户 | `-u 1000:1000` |
| `--network` | 指定网络 | `--network mynet` |
| `--restart` | 重启策略 | `--restart always` |
| `--entrypoint` | 覆盖入口 | `--entrypoint sh` |
| `--privileged` | 特权模式（≈宿主 root） | `--privileged` |
| `--cap-add` | 加能力 | `--cap-add SYS_PTRACE` |
| `--memory` | 内存上限 | `--memory 512m` |
| `--cpus` | CPU 上限 | `--cpus 1.5` |
| `--platform` | 指定架构 | `--platform linux/amd64` |
| `--pull always` | 每次重拉 | `--pull always` |
| `--log-driver` | 日志驱动 | `--log-driver none` |

**典型组合**：

```bash
docker run -d --name web -p 8080:80 -v $(pwd)/html:/usr/share/nginx/html nginx
docker run --rm -it -v $(pwd):/work -w /work golang:1.25 bash
docker run -it --rm -v /var/run/docker.sock:/var/run/docker.sock docker:27-cli sh
```

### 3.2 生命周期

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker ps` | 运行中的容器 | `docker ps` / `docker ps -a` |
| `docker start` | 启动已存在容器 | `docker start deep` |
| `docker stop` | 优雅停止（TERM→10s→KILL） | `docker stop deep` |
| `docker restart` | 重启 | `docker restart deep` |
| `docker kill` | 直接杀 | `docker kill -s SIGKILL deep` |
| `docker rm` | 删容器 | `docker rm -f deep`（-f 强制连运行中一起删） |
| `docker rename` | 改名 | `docker rename old new` |
| `docker update` | 改资源限制 | `docker update --memory 1g deep` |
| `docker wait` | 等容器退出 | `docker wait deep` |
| `docker pause` / `unpause` | 冻结/恢复 | `docker pause deep` |

### 3.3 进容器 / 看日志 / 拷文件

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker exec -it` | 在运行中容器开 shell | `docker exec -it deep bash` |
| `docker exec -u` | 换用户 | `docker exec -it -u root deep bash` |
| `docker exec -w` | 换目录 | `docker exec -w /app deep ls` |
| `docker exec` 单命令 | 跑一条就退出 | `docker exec deep ps aux` |
| `docker logs` | 看日志 | `docker logs deep` |
| `docker logs -f` | 跟随日志 | `docker logs -f --tail 20 deep` |
| `docker cp` | 容器↔宿主拷文件 | `docker cp deep:/app/x ./x` |
| `docker port` | 看端口映射 | `docker port deep` |
| `docker top` | 看容器内进程 | `docker top deep` |
| `docker stats` | 实时资源 | `docker stats --no-stream` |
| `docker diff` | 容器改过哪些文件 | `docker diff deep` |
| `docker inspect` | 元数据（IP/挂载/环境） | `docker inspect deep` |
| `docker attach` | 附到主进程（慎用，Ctrl+C 会杀容器） | `docker attach deep` |

> `docker exec` 和 `docker attach` 的区别：exec 新开进程；attach 连主进程的标准输入输出。

---

## 4. 网络

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker network ls` | 列网络 | `docker network ls` |
| `docker network create` | 建网络 | `docker network create mynet` |
| `docker network inspect` | 看网络详情（含容器 IP） | `docker network inspect mynet` |
| `docker network connect` | 容器加入网络 | `docker network connect mynet web` |
| `docker network disconnect` | 退出网络 | `docker network disconnect mynet web` |
| `docker network rm` | 删网络 | `docker network rm mynet` |
| `docker network prune` | 清无用网络 | `docker network prune` |

```bash
# 同网络内容器名互访
docker network create appnet
docker run -d --name db --network appnet postgres
docker run -d --name api --network appnet myapi
docker exec api ping -c1 db
```

---

## 5. 卷

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker volume ls` | 列卷 | `docker volume ls` |
| `docker volume create` | 建卷 | `docker volume create data` |
| `docker volume inspect` | 卷在宿主哪 | `docker volume inspect data` |
| `docker volume rm` | 删卷 | `docker volume rm data` |
| `docker volume prune` | 清无用卷 | `docker volume prune` |

---

## 6. 系统 / 维护

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker info` | 引擎信息（存储驱动/镜像加速） | `docker info` |
| `docker version` | 客户端+服务端版本 | `docker version` |
| `docker system df` | 占了多少磁盘 | `docker system df -v` |
| `docker system prune` | 清一切无用资源 | `docker system prune -a --volumes` |
| `docker events` | 实时事件流 | `docker events --filter type=container` |
| `docker login` / `logout` | 登录仓库 | `docker login registry.cn-shenzhen.aliyuncs.com` |
| `docker context ls` | 多引擎切换 | `docker context use default` |

---

## 7. compose（v2 是 `docker compose`，老版是 `docker-compose`）

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker compose config` | 验证语法、看最终配置 | `docker compose config` |
| `docker compose up -d` | 起全部 | `docker compose up -d` |
| `docker compose ps` | 看状态 | `docker compose ps` |
| `docker compose logs -f` | 日志 | `docker compose logs -f service_a` |
| `docker compose exec` | 进服务 | `docker compose exec service_a bash` |
| `docker compose run` | 一次性跑 | `docker compose run --rm service_a ls` |
| `docker compose build` | 构建 | `docker compose build --no-cache` |
| `docker compose pull` | 拉镜像 | `docker compose pull` |
| `docker compose restart` | 重启 | `docker compose restart` |
| `docker compose stop` / `start` | 停/启 | `docker compose stop` |
| `docker compose down` | 停并删容器/网络（卷留） | `docker compose down` |
| `docker compose down -v` | 连卷一起删 | `docker compose down -v` |

`compose.yaml` 最小结构：

```yaml
services:
  web:
    image: nginx:1.27
    ports: ["8080:80"]
    volumes: ["./html:/usr/share/nginx/html:ro"]
    environment: [TZ=Asia/Shanghai]
    restart: unless-stopped
```

---

## 8. buildx 与仓库

### 8.1 buildx

| 命令 | 作用 | 示例 |
|---|---|---|
| `docker buildx ls` | 列构建器 | `docker buildx ls` |
| `docker buildx create` | 建构建器 | `docker buildx create --name b1 --use` |
| `docker buildx inspect` | 看构建器能力 | `docker buildx inspect --bootstrap` |
| `docker buildx build` | 多平台构建 | `docker buildx build --platform linux/amd64,linux/arm64 -t me/app:1 . --push` |

### 8.2 推私有仓库三步

```bash
docker login registry.cn-shenzhen.aliyuncs.com
docker tag myapp:1 registry.cn-shenzhen.aliyuncs.com/ns/myapp:1
docker push registry.cn-shenzhen.aliyuncs.com/ns/myapp:1
```

### 8.3 国内镜像加速（写 `/etc/docker/daemon.json`）

```json
{ "registry-mirrors": ["https://docker.m.daocloud.io"] }
```

改完 `sudo systemctl restart docker`（Docker Desktop 里在 Settings → Docker Engine 改）。

---

## 9. Dockerfile 速查

| 指令 | 作用 | 示例 |
|---|---|---|
| `FROM` | 基础镜像 | `FROM debian:12` |
| `RUN` | 构建时执行 | `RUN apt update && apt install -y curl` |
| `COPY` | 从构建上下文复制 | `COPY app /app` |
| `ADD` | 同 COPY，且能解压/拉 URL | `ADD x.tar.gz /opt` |
| `ENV` | 环境变量 | `ENV MUXI=MUXI` |
| `WORKDIR` | 工作目录 | `WORKDIR /app` |
| `EXPOSE` | 声明端口（只是声明） | `EXPOSE 8080` |
| `USER` | 运行用户 | `USER 1000` |
| `VOLUME` | 声明卷 | `VOLUME /data` |
| `CMD` | 默认启动命令（可被覆盖） | `CMD ["sh"]` |
| `ENTRYPOINT` | 入口（更"硬"） | `ENTRYPOINT ["/bin/sh","-c"]` |

> `CMD` 与 `ENTRYPOINT` 同时存在时：ENTRYPOINT 是程序，CMD 是默认参数。

---

## 10. 常见报错对照（都是我们踩过的）

| 报错 | 原因 | 修法 |
|---|---|---|
| `no such file or directory`（跑二进制时） | 架构不对 / 缺 glibc / shebang 的 `\r` | `file`/`ldd` 查；`--platform`；`dos2unix` |
| `port is already allocated` | 宿主端口被占 | `ss -ltnp \| grep 8080`，`docker ps` 找占用者 |
| `permission denied`（连 docker.sock） | 不在 docker 组 | `sudo usermod -aG docker $USER` 重登 |
| `pull access denied` | 私有仓库/名字拼错 | `docker login`、查 tag |
| `manifest unknown` | tag 不存在 | `docker manifest inspect` / 看仓库页面 |
| `docker: not found` | PATH/集成没开 | 查 Docker Desktop → Resources → WSL integration |
| 容器起来就退出 | CMD 跑完即退，或前台进程崩 | `docker logs`；`docker run -it ... sh` 调试 |
| `exec format error` | 架构/脚本格式 | `--platform`；`file` 确认 |
| `iptables failed` | 防火墙/内核模块 | 重启 docker；检查 `br_netfilter` |
| 磁盘满 | 镜像/日志堆积 | `docker system df` → `prune` |

---

## 11. 常用组合拳

```bash
# 彻底清理（腾空间）
docker system prune -a --volumes -f

# 备份一个容器成镜像再导出
docker commit deep mydeep:snap
docker save -o deep-snap.tar mydeep:snap

# 拷出容器里的答案文件
docker cp deep:/opt/lib/b/X/V/4/a/Q/=/=/docker-compose.yaml ./

# 看容器真实 IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' deep

# 进容器但换 root 用户
docker exec -it -u root deep bash

# 找出谁占了 8080
docker ps --format '{{.Names}}\t{{.Ports}}' | grep 8080

# 一次性临时环境
docker run --rm -it alpine sh
```

---

## 12. 安全边界（做 CTF 必看）

- 挂载 `/var/run/docker.sock` = 把引擎 root 权限交给容器里的进程（`docker run -v /:/host` 就能看整台宿主）。
- `--privileged` ≈ 宿主 root，能挂盘、改内核参数。
- 容器不是沙箱边界：**同一内核**，逃逸类题目都靠这个。
- 反过来：看到别人给了你 sock，先想"我能不能用它在宿主上跑命令"。
