| 命令 | 干什么 | 典型写法 |
|---|---|---|
| `pwd` | 我在哪 | `pwd` |
| `ls` | 看目录 | `ls -la`、`ls -lh` |
| `cd` | 换目录 | `cd /opt`、`cd ..`、`cd ~` |
| `cat` | 看文件 | `cat journal1` |
| `less` | 翻页看 | `less big.log`，`q` 退出 |
| `file` | 判断类型 | `file ==Qa4VXb` |
| `head/tail` | 头/尾 | `tail -20 app.log` |
| `grep` | 筛行 | `grep -i pem`、`grep -r flag /` |
| `find` | 找文件 | `find / -name "*.pem" 2>/dev/null` |
| `ps` | 看进程 | `ps aux`、`ps -ef` |
| `kill` | 杀进程 | `kill -9 <PID>` |
| `lsof` | 谁占着文件/端口 | `lsof -i:23333` |
| `strings` | 从二进制里捞文字 | `strings ./bin \| grep -i key` |
| `base64` | 编解码 | `echo bXV4aQ== \| base64 -d` |
| `cp/mv/rm` | 复制/移动/删除 | `cp -r a b` |
| `chmod` | 改权限 | `chmod 600 secret.pem` |
| `tar` | 打包/解包 | `tar -xf x.tar -C out` |
| `curl` | 发 HTTP 请求 | `curl -F 'image=@a.tar' URL` |

```
$ echo hello > a.txt       # > 覆盖写入
$ echo world >> a.txt      # >> 追加
$ cat < a.txt              # < 从文件读入
$ ls /root > out.txt 2> err.txt   # 正常输出→out.txt，错误→err.txt
$ cmd > /dev/null 2>&1     # 正常和错误全部丢掉（/dev/null 是黑洞）
```
```
$ mkdir -p a/b/c        # -p 连父目录一起建
$ cp 源 目标            # 复制文件
$ cp -r 源目录 目标目录  # -r 复制目录（递归）
$ mv 旧名 新名          # 改名 / 移动
$ rm 文件               # 删除（不进回收站！）
$ rm -rf 目录           # 递归强制删除（最危险，慎用）
$ touch 新文件          # 创建空文件 / 更新时间戳
$ chmod 600 文件        # 改权限（见第 8 节）
```

