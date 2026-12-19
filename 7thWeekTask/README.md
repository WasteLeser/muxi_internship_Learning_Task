## 接口

需要登录的接口在请求头里带 `Authorization: <token>`（登录返回的 token）。

| 方法 | 路径 | 权限 | 请求体 |
|---|---|---|---|
| POST | `/api/register` | 公开 | `{"username":"tom","password":"123456"}` |
| POST | `/api/login` | 公开 | `{"username":"tom","password":"123456"}` |
| GET | `/api/books` | 登录 | — |
| GET | `/api/books/:id` | 登录 | — |
| POST | `/api/books` | 管理员 | `{"title":"Go语言","author":"张三","stock":3}` |
| PUT | `/api/books/:id` | 管理员 | `{"title":"Go语言","author":"张三","stock":5}` |
| DELETE | `/api/books/:id` | 管理员 | — |
| POST | `/api/borrow` | 登录 | `{"book_id":1}` |
| POST | `/api/return` | 登录 | `{"book_id":1}` |
| GET | `/api/borrows` | 登录 | — |