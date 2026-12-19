package main

//此版本有部分功能的完善借助了ai
import (
	"database/sql"
	"fmt"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	_ "github.com/go-sql-driver/mysql" //在func ensureDatabase()中用到，这里我不太懂，因为gorm中没有原生创建数据库的方法，所以我借用了一下ai的建议
	gormmysql "gorm.io/driver/mysql"
	"gorm.io/gorm"
)

// User 用户表，Role 为 admin 的是管理员，user 是普通用户
type User struct {
	ID       uint   `gorm:"primaryKey"`
	Username string `gorm:"unique"`
	Password string
	Role     string
}

// Book 图书表
type Book struct {
	ID     uint `gorm:"primaryKey"`
	Title  string
	Author string
	Stock  int
}

// Borrow 借阅记录表
type Borrow struct {
	ID     uint `gorm:"primaryKey"`
	UserID uint
	BookID uint
	Status string // borrowed 借出中，returned 已归还
}

var db *gorm.DB
var tokens = map[string]User{} // token -> 当前登录用户

// 登录校验：没登录返回 401
func auth() gin.HandlerFunc {
	return func(c *gin.Context) {
		u, ok := tokens[c.GetHeader("Authorization")]
		if !ok {
			c.JSON(http.StatusUnauthorized, gin.H{"msg": "请先登录"})
			c.Abort()
			return
		}
		c.Set("user", u)
		c.Next()
	}
}

// 管理员校验：不是管理员返回 403
func adminOnly() gin.HandlerFunc {
	return func(c *gin.Context) {
		if c.MustGet("user").(User).Role != "admin" {
			c.JSON(http.StatusForbidden, gin.H{"msg": "需要管理员权限"})
			c.Abort()
			return
		}
		c.Next()
	}
}

// 注册（新用户都是普通用户）
func register(c *gin.Context) {
	var u User
	if err := c.ShouldBindJSON(&u); err != nil || u.Username == "" || u.Password == "" {
		c.JSON(http.StatusBadRequest, gin.H{"msg": "用户名和密码不能为空"})
		return
	}
	u.ID = 0
	u.Role = "user"
	if db.Create(&u).Error != nil {
		c.JSON(http.StatusBadRequest, gin.H{"msg": "用户名已存在"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"msg": "注册成功"})
}

// 登录，返回 token
func login(c *gin.Context) {
	var in struct {
		Username string `json:"username"`
		Password string `json:"password"`
	}
	c.ShouldBindJSON(&in)
	var u User
	if db.Where("username = ? AND password = ?", in.Username, in.Password).First(&u).Error != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"msg": "用户名或密码错误"})
		return
	}
	token := fmt.Sprintf("%d", time.Now().UnixNano())
	tokens[token] = u
	c.JSON(http.StatusOK, gin.H{"token": token})
}

// 查全部图书
func listBooks(c *gin.Context) {
	var books []Book
	db.Find(&books)
	c.JSON(http.StatusOK, books)
}

// 查一本书
func getBook(c *gin.Context) {
	var b Book
	if db.First(&b, c.Param("id")).Error != nil {
		c.JSON(http.StatusNotFound, gin.H{"msg": "图书不存在"})
		return
	}
	c.JSON(http.StatusOK, b)
}

// 管理员加书
func createBook(c *gin.Context) {
	var b Book
	if err := c.ShouldBindJSON(&b); err != nil || b.Title == "" {
		c.JSON(http.StatusBadRequest, gin.H{"msg": "参数错误"})
		return
	}
	b.ID = 0
	db.Create(&b)
	c.JSON(http.StatusOK, gin.H{"msg": "添加成功", "data": b})
}

// 管理员改书
func updateBook(c *gin.Context) {
	var b Book
	if db.First(&b, c.Param("id")).Error != nil {
		c.JSON(http.StatusNotFound, gin.H{"msg": "图书不存在"})
		return
	}
	c.ShouldBindJSON(&b)
	db.Save(&b)
	c.JSON(http.StatusOK, gin.H{"msg": "修改成功"})
}

// 管理员删书
func deleteBook(c *gin.Context) {
	db.Delete(&Book{}, c.Param("id"))
	c.JSON(http.StatusOK, gin.H{"msg": "删除成功"})
}

// 借书：库存减 1，新增一条借阅记录
func borrowBook(c *gin.Context) {
	var in struct {
		BookID uint `json:"book_id"`
	}
	c.ShouldBindJSON(&in)
	u := c.MustGet("user").(User)
	var b Book
	if db.First(&b, in.BookID).Error != nil {
		c.JSON(http.StatusNotFound, gin.H{"msg": "图书不存在"})
		return
	}
	if b.Stock <= 0 {
		c.JSON(http.StatusBadRequest, gin.H{"msg": "库存不足"})
		return
	}
	b.Stock--
	db.Save(&b)
	db.Create(&Borrow{UserID: u.ID, BookID: b.ID, Status: "borrowed"})
	c.JSON(http.StatusOK, gin.H{"msg": "借书成功"})
}

// 还书：记录改成 returned，库存加 1
func returnBook(c *gin.Context) {
	var in struct {
		BookID uint `json:"book_id"`
	}
	c.ShouldBindJSON(&in)
	u := c.MustGet("user").(User)
	var record Borrow
	if db.Where("user_id = ? AND book_id = ? AND status = ?", u.ID, in.BookID, "borrowed").First(&record).Error != nil {
		c.JSON(http.StatusBadRequest, gin.H{"msg": "没有借这本书"})
		return
	}
	record.Status = "returned"
	db.Save(&record)
	var b Book
	db.First(&b, record.BookID)
	b.Stock++
	db.Save(&b)
	c.JSON(http.StatusOK, gin.H{"msg": "还书成功"})
}

// 借阅记录：管理员看全部，普通用户看自己的
func listBorrows(c *gin.Context) {
	u := c.MustGet("user").(User)
	var list []Borrow
	if u.Role == "admin" {
		db.Find(&list)
	} else {
		db.Where("user_id = ?", u.ID).Find(&list)
	}
	c.JSON(http.StatusOK, list)
}

// 数据库不存在就自动创建，省得每次手动去建。GORM 没有专门“创建数据库”的方法所以我借用了一下ai
func ensureDatabase() {
	// 这个连接先不选数据库，这样才能执行 CREATE DATABASE
	conn, err := sql.Open("mysql", "root:185107hll@tcp(127.0.0.1:3306)/?charset=utf8mb4&parseTime=True&loc=Local")
	if err != nil {
		panic("连接 MySQL 失败: " + err.Error())
	}
	defer conn.Close()
	if _, err = conn.Exec("CREATE DATABASE IF NOT EXISTS library_db CHARACTER SET utf8mb4"); err != nil {
		panic("创建数据库失败: " + err.Error())
	}
}

func main() {
	// 先自动建库，再连接本机 MySQL
	ensureDatabase()
	dsn := "root:185107hll@tcp(127.0.0.1:3306)/library_db?charset=utf8mb4&parseTime=True&loc=Local"
	var err error
	db, err = gorm.Open(gormmysql.Open(dsn), &gorm.Config{})
	if err != nil {
		panic("连接数据库失败: " + err.Error())
	}
	db.AutoMigrate(&User{}, &Book{}, &Borrow{})

	// 没有默认管理员就创建一个：admin / admin123
	var count int64
	db.Model(&User{}).Where("username = ?", "admin").Count(&count)
	if count == 0 {
		db.Create(&User{Username: "admin", Password: "admin123", Role: "admin"})
	}

	r := gin.Default()

	// 公开接口
	r.POST("/api/register", register)
	r.POST("/api/login", login)

	// 登录后可用
	r.GET("/api/books", auth(), listBooks)
	r.GET("/api/books/:id", auth(), getBook)
	r.POST("/api/borrow", auth(), borrowBook)
	r.POST("/api/return", auth(), returnBook)
	r.GET("/api/borrows", auth(), listBorrows)

	// 管理员可用
	r.POST("/api/books", auth(), adminOnly(), createBook)
	r.PUT("/api/books/:id", auth(), adminOnly(), updateBook)
	r.DELETE("/api/books/:id", auth(), adminOnly(), deleteBook)

	r.Run(":8080")
}
