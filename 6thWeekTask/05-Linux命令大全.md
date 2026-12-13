# Linux 命令大全（带示例）

> 用法：`Ctrl+F` 搜命令名。左边"场景"帮你快速定位，右边"示例"直接抄。
> 标 ⚠️ 的是危险命令。
>
> **你的机器**：WSL 里是 **Fedora 44**（不是 Ubuntu），包管理用 `dnf` 不是 `apt`；
> 且是精简安装，`hostname`、`openssl`、`vim`、`strings`、`xxd`、`bc` 默认没装，
> 需要时先装：
> ```bash
> sudo dnf install -y openssl vim-enhanced binutils util-linux bc
> ```

---

## 1. 认识环境

| 命令 | 作用 | 示例 |
|---|---|---|
| `uname -a` | 内核/系统信息 | `uname -a` |
| `hostname` | 主机名（容器里=容器 ID 前 12 位） | `hostname` |
| `whoami` | 当前用户 | `whoami` |
| `id` | 用户/组/UID | `id` |
| `who` / `w` | 谁在线 | `w` |
| `uptime` | 开机多久、负载 | `uptime` |
| `date` | 时间 | `date '+%F %T'` |
| `last` | 登录历史 | `last -n 5` |

---

## 2. 目录与文件：浏览

| 命令 | 作用 | 示例 |
|---|---|---|
| `pwd` | 当前目录 | `pwd` |
| `ls` | 列目录 | `ls -lah` / `ls -lt` / `ls -i` |
| `tree` | 树形显示 | `tree -L 2` |
| `stat` | 文件详细元数据 | `stat file.txt` |
| `file` | 判断文件类型 | `file ./bin` |
| `du` | 目录/文件占多大 | `du -sh *` |
| `df` | 磁盘剩余 | `df -h` |
| `mount` | 挂载列表 | `mount \| grep docker` |
| `lsblk` | 块设备 | `lsblk -f` |

**`ls` 常用参数**：`-l` 长格式 · `-a` 含隐藏 · `-h` 人类可读 · `-t` 按时间 · `-S` 按大小 · `-R` 递归 · `-i` inode

---

## 3. 目录与文件：增删改

| 命令 | 作用 | 示例 |
|---|---|---|
| `touch` | 建空文件/更新时间 | `touch a.txt` |
| `mkdir` | 建目录 | `mkdir -p a/b/c` |
| `cp` | 复制 | `cp -r src dst` / `cp -a src dst` |
| `mv` | 移动/改名 | `mv a.txt b.txt` |
| `rm` ⚠️ | 删除（不进回收站） | `rm -rf dir` |
| `ln -s` | 建软链接 | `ln -s /usr/bin/python3 py` |
| `realpath` | 解析真实路径 | `realpath ./py` |
| `readlink -f` | 同上 | `readlink -f ./py` |
| `truncate` | 改文件大小 | `truncate -s 0 app.log` |
| `shred` | 安全擦除 | `shred -u secret.txt` |

---

## 4. 查看内容

| 命令 | 作用 | 示例 |
|---|---|---|
| `cat` | 全量打印 | `cat -n file` |
| `tac` | 倒序打印 | `tac file` |
| `less` | 分页（q 退出） | `less big.log` |
| `more` | 分页（简单版） | `more file` |
| `head` | 前 N 行 | `head -20 file` |
| `tail` | 后 N 行 / 跟随 | `tail -f app.log` |
| `nl` | 加行号 | `nl -ba file` |
| `wc` | 统计行/词/字节 | `wc -l file` |
| `od` / `xxd` / `hexdump` | 十六进制 | `xxd file \| head` |
| `strings` | 从二进制中提取可读字符串 | `strings bin \| grep -i flag` |
| `diff` | 比较两文件 | `diff a b` |
| `cmp` | 逐字节比较 | `cmp a b` |

---

## 5. 文本处理（管道常客）

| 命令 | 作用 | 示例 |
|---|---|---|
| `grep` | 按行筛选 | `grep -rin "flag" .` |
| `sort` | 排序 | `sort -n -r file` |
| `uniq` | 去重（需先 sort） | `sort file \| uniq -c` |
| `cut` | 按列切 | `cut -d: -f1 /etc/passwd` |
| `tr` | 字符替换/删除 | `tr 'a-z' 'A-Z' < f` |
| `sed` | 流编辑（替换） | `sed -i 's/old/new/g' f` |
| `awk` | 按列处理 | `awk '{print $1}' f` |
| `paste` | 按行合并文件 | `paste a b` |
| `join` | 按公共列合并 | `join a b` |
| `tee` | 一边输出一边写文件 | `cmd \| tee out.log` |
| `xargs` | 把输入变成参数 | `find . -name '*.tmp' \| xargs rm` |

> **安全提示**：`xargs rm` 遇到怪文件名会出事，测试时先 `xargs echo`。

---

## 6. 查找

| 命令 | 作用 | 示例 |
|---|---|---|
| `find` | 按条件找文件 | `find / -name "*.pem" 2>/dev/null` |
| `find -type` | 按类型 | `find . -type f -name "*.log"` |
| `find -mtime` | 按修改时间 | `find . -mtime -1`（一天内） |
| `find -exec` | 找到就执行 | `find . -name "*.tmp" -exec rm {} \;` |
| `locate` | 数据库查找（快） | `locate nginx.conf` |
| `which` | 命令在哪 | `which docker` |
| `whereis` | 程序/手册/源码位置 | `whereis bash` |
| `type` | 是别名/内建/外部命令 | `type ls` |
| `grep -r` | 递归搜内容 | `grep -rn "TODO" src/` |

---

## 7. 权限与用户

| 命令 | 作用 | 示例 |
|---|---|---|
| `chmod` | 改权限 | `chmod 600 secret.pem` / `chmod +x run.sh` |
| `chown` | 改属主 | `chown -R kyou:kyou dir` |
| `chgrp` | 改属组 | `chgrp docker file` |
| `umask` | 默认权限掩码 | `umask 022` |
| `sudo` | 以 root 执行 | `sudo -i` |
| `su` | 切换用户 | `su - root` |
| `passwd` | 改密码 | `passwd` |
| `getfacl` / `setfacl` | 细粒度 ACL | `setfacl -m u:bob:r-- f` |

**权限速记**：`r=4 w=2 x=1`；`644`=属主读写、其他人只读；`755`=属主全权、其他读+执行；`600`=只有属主能读。

---

## 8. 进程与作业

| 命令 | 作用 | 示例 |
|---|---|---|
| `ps aux` | 所有进程 | `ps aux \| grep python` |
| `ps -ef` | 含 PPID 的全量 | `ps -ef --forest` |
| `top` / `htop` | 实时监控 | `top`（q 退出） |
| `pgrep` | 按名字找 PID | `pgrep -f observer` |
| `kill` | 发信号（默认 TERM） | `kill 1234` |
| `kill -9` | 强杀（SIGKILL） | `kill -9 1234` |
| `pkill` | 按名字杀 | `pkill -9 -f observer` |
| `jobs` / `fg` / `bg` | 作业控制 | `jobs` |
| `nohup` | 退出终端仍运行 | `nohup ./app > app.log 2>&1 &` |
| `nice` / `renice` | 调优先级 | `nice -n 10 ./app` |
| `strace` | 跟踪系统调用 | `strace -f -e openat ./bin` |
| `lsof` | 谁打开了文件/端口 | `lsof -i:8080` / `lsof -p 1234` |
| `fuser` | 谁占着文件 | `fuser -v 8080/tcp` |
| `watch` | 定时重跑 | `watch -n 1 'ps aux \| wc -l'` |
| `time` | 计时 | `time ./build.sh` |

---

## 9. 系统与内核

| 命令 | 作用 | 示例 |
|---|---|---|
| `free -h` | 内存 | `free -h` |
| `vmstat 1` | 系统活动 | `vmstat 1 5` |
| `dmesg` | 内核日志 | `dmesg \| tail` |
| `journalctl` | systemd 日志 | `journalctl -u docker -n 50` |
| `systemctl` | 服务管理 | `systemctl status docker` |
| `lsmod` | 已加载模块 | `lsmod \| grep overlay` |
| `sysctl -a` | 内核参数 | `sysctl net.ipv4.ip_forward` |
| `ulimit -a` | 资源限制 | `ulimit -n` |
| `env` / `printenv` | 环境变量 | `printenv \| grep -i proxy` |
| `export` | 设置变量 | `export MUXI=MUXI` |
| `history` | 命令历史 | `history \| tail -20` |
| `alias` | 别名 | `alias ll='ls -alh'` |
| `crontab -e` | 定时任务 | `crontab -l` |
| `ldd` | 动态库依赖 | `ldd ./bin` |
| `openssl` | 加解密/摘要 | `openssl rand -hex 16` |

---

## 10. 网络

| 命令 | 作用 | 示例 |
|---|---|---|
| `ip addr` | 网卡/IP | `ip -br addr` |
| `ip route` | 路由表 | `ip route` |
| `ping` | 连通性 | `ping -c 3 1.1.1.1` |
| `ss` | 端口/连接（替代 netstat） | `ss -ltnp` |
| `netstat` | 同上（老系统） | `netstat -tulpn` |
| `curl` | HTTP 请求 | `curl -I https://x.com` |
| `curl -F` | 上传文件 | `curl -F 'image=@a.tar' URL` |
| `wget` | 下载 | `wget -O f.zip URL` |
| `nc` | 端口探测/聊天 | `nc -zv 127.0.0.1 8080` |
| `dig` / `nslookup` | DNS | `dig example.com +short` |
| `ssh` | 远程登录 | `ssh -p 22 user@host` |
| `ssh -L` | 本地转发 | `ssh -L 8080:localhost:80 user@host` |
| `scp` | 远程复制 | `scp a.txt user@host:/tmp/` |
| `rsync` | 增量同步 | `rsync -av src/ user@host:/dst/` |
| `iptables -L` | 防火墙规则 | `sudo iptables -L -n` |
| `tcpdump` | 抓包 | `sudo tcpdump -i any port 80` |

---

## 11. 压缩与打包

| 命令 | 作用 | 示例 |
|---|---|---|
| `tar -czf` | 打包+压缩 | `tar -czf x.tar.gz dir/` |
| `tar -xzf` | 解压 | `tar -xzf x.tar.gz -C out/` |
| `tar -tf` | 只看列表 | `tar -tf x.tar.gz` |
| `tar -xf` | 解压（自动识别） | `tar -xf x.tar` |
| `gzip` / `gunzip` | 压缩/解压单文件 | `gzip big.log` |
| `zcat` | 直接看压缩内容 | `zcat x.gz \| head` |
| `zip` / `unzip` | zip 格式 | `unzip -l x.zip` |
| `xz` / `unxz` | 高压缩比 | `xz -9 big.iso` |
| `base64` | 编解码 | `echo bXV4aQ== \| base64 -d` |
| `md5sum` / `sha256sum` | 校验和 | `sha256sum x.tar` |

---

## 12. 磁盘与用户管理

| 命令 | 作用 | 示例 |
|---|---|---|
| `df -h` | 分区剩余 | `df -h` |
| `du -sh` | 目录大小 | `du -sh /var/lib/docker` |
| `fdisk -l` | 分区表 | `sudo fdisk -l` |
| `mkfs.ext4` | 格式化 | `sudo mkfs.ext4 /dev/sdb1` |
| `mount` / `umount` | 挂载/卸载 | `sudo mount /dev/sdb1 /mnt` |
| `useradd` / `adduser` | 建用户 | `sudo useradd -m bob` |
| `usermod -aG` | 加组 | `sudo usermod -aG docker bob` |
| `groups` | 看用户组 | `groups bob` |
| `chsh` | 改 shell | `chsh -s /bin/bash` |

---

## 13. 包管理（按发行版）

| 系统 | 安装 | 搜索 | 删除 | 更新索引 |
|---|---|---|---|---|
| Debian/Ubuntu | `apt install pkg` | `apt search pkg` | `apt remove pkg` | `apt update` |
| 低层 deb | `dpkg -i x.deb` | `dpkg -l` | `dpkg -r pkg` | — |
| RHEL/CentOS | `dnf install pkg` | `dnf search pkg` | `dnf remove pkg` | `dnf makecache` |
| Alpine | `apk add pkg` | `apk search pkg` | `apk del pkg` | `apk update` |
| Arch | `pacman -S pkg` | `pacman -Ss pkg` | `pacman -R pkg` | `pacman -Sy` |

---

## 14. 重定向、管道、通配符、变量

```bash
# 重定向
cmd > out.txt          # 覆盖标准输出
cmd >> out.txt         # 追加
cmd 2> err.txt         # 只重定向错误
cmd &> all.txt         # 输出+错误
cmd < in.txt           # 从文件读入
cmd 2>/dev/null        # 丢弃错误

# 管道
ls | grep txt
ps -ef | grep docker | grep -v grep

# 通配符
*.log        # 任意 .log
data?.csv    # 单字符
[abc].txt    # a/b/c 之一
{a,b}.txt    # 展开成 a.txt b.txt

# 变量
NAME=world; echo "hi $NAME"
echo $((1+2*3))         # 算术
echo $(date)            # 命令替换
echo `date`             # 老写法
```

---

## 15. 常用组合（直接抄）

```bash
# 找大文件
du -ah . | sort -rh | head -10

# 按端口找进程并杀掉
lsof -ti:8080 | xargs kill -9

# 全盘搜关键字（安静模式）
grep -rin "password" /etc 2>/dev/null

# 看目录里最近改的 10 个文件
ls -lt | head

# 统计代码行数
find . -name "*.go" | xargs wc -l | tail -1

# 实时看日志里含 error 的行
tail -f app.log | grep --line-buffered -i error

# 找出 7 天前的日志并删除（先 echo 确认！）
find /var/log -name "*.log" -mtime +7 -exec echo {} \;

# 把二进制里所有字符串存下来
strings bin > strings.txt
```

---

## 16. 排错顺序（背下来）

1. **看报错原文**：`2>&1 | head -50`
2. **看它在不在**：`which`、`ls -l`、`file`
3. **看它在等什么**：`/proc/<pid>/fd`、`strace -p <pid>`
4. **看权限**：`ls -l`、`id`
5. **看端口/网络**：`ss -ltnp`、`curl -v`
6. **看日志**：`journalctl`、`tail -f`
7. **最后才猜**：改一个变量、重跑一次

> ⚠️ 三不要：不要在 `/` 下 `rm -rf`；不要 `chmod -R 777 /`；不要在没 `echo` 确认前跑 `find ... -exec rm`。
