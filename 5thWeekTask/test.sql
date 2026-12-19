
-- ============================================================================
-- MySQL 用法演示脚本
-- 目标库：db_test        适用：MySQL 8.0+ / 26.x
-- 用法：在 Database Client 里全选本文件，右键 Run（或 Ctrl+Enter）从上到下执行
-- 说明：所有演示对象都以 demo_ 开头，不会碰你自己的表；脚本可重复执行
-- ============================================================================

CREATE DATABASE IF NOT EXISTS db_test
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE db_test;
SET NAMES utf8mb4;

-- 0. 清理上一次的演示对象（DROP ... IF EXISTS 保证可重复执行）
DROP VIEW  IF EXISTS demo_v_emp_salary;
DROP TABLE IF EXISTS demo_score;
DROP TABLE IF EXISTS demo_course;
DROP TABLE IF EXISTS demo_emp_bak;
DROP TABLE IF EXISTS demo_emp;
DROP TABLE IF EXISTS demo_dept;


-- ============================================================================
-- 1. DDL：建表
--    演示：数据类型、主键、自增、唯一键、普通索引、外键与级联、默认值、注释
-- ============================================================================

CREATE TABLE demo_dept (
  id         INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT '部门编号',
  name       VARCHAR(32)   NOT NULL                COMMENT '部门名称',
  city       VARCHAR(32)   NOT NULL DEFAULT '武汉'  COMMENT '所在城市',
  budget     DECIMAL(12,2) NOT NULL DEFAULT 0.00   COMMENT '年度预算',
  created_at DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_dept_name (name)                   -- 部门名不能重复
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='部门表';

CREATE TABLE demo_emp (
  id         INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  name       VARCHAR(32)   NOT NULL,
  email      VARCHAR(64)   NOT NULL,
  dept_id    INT UNSIGNED  NULL                    COMMENT '所属部门，NULL 表示待分配',
  manager_id INT UNSIGNED  NULL                    COMMENT '直属上级，NULL 表示老板',
  salary     DECIMAL(10,2) NOT NULL DEFAULT 0.00   COMMENT '月薪，钱一律用 DECIMAL',
  bonus      DECIMAL(10,2) NULL                    COMMENT '奖金，NULL 表示未定',
  hiredate   DATE          NOT NULL,
  level      ENUM('初级','中级','高级','专家') NOT NULL DEFAULT '初级',
  profile    JSON          NULL                    COMMENT '扩展信息，MySQL 5.7+',
  PRIMARY KEY (id),
  UNIQUE KEY uk_emp_email (email),
  KEY idx_emp_dept (dept_id),                      -- 外键列一定要有索引
  KEY idx_emp_salary (salary),
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id) REFERENCES demo_dept (id)
    ON DELETE SET NULL                             -- 部门没了，员工保留但 dept_id 置空
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='员工表';

CREATE TABLE demo_course (
  id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name   VARCHAR(64)  NOT NULL,
  credit TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uk_course_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程表';

-- 复合主键：一个学生一门课只能有一条成绩
CREATE TABLE demo_score (
  student_id INT UNSIGNED NOT NULL,
  course_id  INT UNSIGNED NOT NULL,
  score      DECIMAL(5,2) NULL,
  exam_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (student_id, course_id),
  KEY idx_score_course (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩表';

-- 查看表结构
DESC demo_emp;


-- ============================================================================
-- 2. DDL 改表：ALTER
-- ============================================================================

ALTER TABLE demo_emp ADD COLUMN phone VARCHAR(20) NULL AFTER email;   -- 加列并指定位置
ALTER TABLE demo_emp MODIFY COLUMN phone VARCHAR(32) NULL;            -- 改类型
ALTER TABLE demo_emp CHANGE COLUMN phone mobile VARCHAR(32) NULL;     -- 改名 + 改类型
ALTER TABLE demo_emp ADD INDEX idx_emp_name (name);                   -- 加索引
ALTER TABLE demo_emp DROP INDEX idx_emp_name;                         -- 删索引
ALTER TABLE demo_emp RENAME COLUMN mobile TO phone;                   -- 只改名


-- ============================================================================
-- 3. DML：插入数据
-- ============================================================================

-- 3.1 多行插入（一条 INSERT 写多行，比循环单条快得多）
INSERT INTO demo_dept (name, city, budget) VALUES
  ('后端组',   '武汉', 1200000.00),
  ('前端组',   '武汉',  800000.00),
  ('数据组',   '上海',  950000.00),
  ('测试组',   '武汉',  300000.00),
  ('已撤销组', '北京',       0.00);

INSERT INTO demo_emp (name, email, dept_id, manager_id, salary, bonus, hiredate, level, profile) VALUES
  ('张伟', 'zhangwei@muxi.com', 1,    NULL, 25000.00, 8000.00, '2019-03-01', '专家', '{"skills":["Go","MySQL"],"remote":true}'),
  ('李娜', 'lina@muxi.com',     1,    1,    18000.00, 5000.00, '2020-07-15', '高级', '{"skills":["Go","Redis"]}'),
  ('王强', 'wangqiang@muxi.com',1,    1,    15000.00, NULL,    '2021-09-01', '中级', '{"skills":["Go"]}'),
  ('赵敏', 'zhaomin@muxi.com',  2,    NULL, 22000.00, 6000.00, '2018-05-20', '专家', '{"skills":["TypeScript","Vue"]}'),
  ('陈晨', 'chenchen@muxi.com', 2,    4,    12000.00, NULL,    '2022-03-10', '初级', '{"skills":["HTML","CSS"]}'),
  ('刘洋', 'liuyang@muxi.com',  3,    NULL, 21000.00, 7000.00, '2019-11-01', '高级', '{"skills":["Python","SQL"]}'),
  ('孙悦', 'sunyue@muxi.com',   3,    6,    16000.00, 3000.00, '2021-06-18', '中级', '{"skills":["SQL"]}'),
  ('周杰', 'zhoujie@muxi.com',  5,    NULL,  9000.00, NULL,    '2023-02-01', '初级', NULL);

INSERT INTO demo_course (name, credit) VALUES
  ('数据库原理', 3), ('Go 程序设计', 4), ('计算机网络', 3), ('操作系统', 4);

-- 3.2 INSERT ... SELECT：把查询结果插进另一张表
CREATE TABLE demo_emp_bak (
  id     INT UNSIGNED  NOT NULL,
  name   VARCHAR(32)   NOT NULL,
  salary DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO demo_emp_bak (id, name, salary)
SELECT id, name, salary FROM demo_emp WHERE salary >= 15000;

SELECT * FROM demo_emp_bak;

-- 3.3 主键/唯一键冲突时改用更新（VALUES() 写法已废弃，用行别名）
INSERT INTO demo_dept (name, city, budget) VALUES ('后端组', '武汉', 1500000.00) AS incoming
ON DUPLICATE KEY UPDATE budget = incoming.budget, city = incoming.city;

-- 3.4 批量成绩（NULL 表示缺考）
INSERT INTO demo_score (student_id, course_id, score) VALUES
  (1,1,95),(1,2,88),(1,3,76),
  (2,1,82),(2,2,91),
  (3,1,NULL),(3,2,67),(3,4,80),
  (4,1,78),(4,3,88),
  (6,1,92),(6,2,85),(6,4,79),
  (7,3,64);


-- ============================================================================
-- 4. DML：更新与删除
-- ============================================================================

UPDATE demo_emp SET salary = salary * 1.10 WHERE dept_id = 1;          -- 按条件涨薪
UPDATE demo_emp SET bonus = 0 WHERE bonus IS NULL;                      -- NULL 要用 IS NULL
UPDATE demo_emp SET level = '中级' WHERE hiredate < '2021-01-01' AND level = '初级';

UPDATE demo_emp e
  JOIN demo_dept d ON d.id = e.dept_id
SET e.bonus = e.bonus + 1000
WHERE d.city = '上海';                                                  -- 连接更新

DELETE FROM demo_emp_bak WHERE salary < 15000;                          -- 条件删除
DELETE FROM demo_score WHERE score IS NULL;                             -- 删除缺考记录

-- 演示外键级联：删掉「已撤销组」，属于它的人 dept_id 会变成 NULL
DELETE FROM demo_dept WHERE name = '已撤销组';

SELECT id, name, dept_id FROM demo_emp ORDER BY id;


-- ============================================================================
-- 5. 查询：单表
-- ============================================================================

-- 5.1 基本筛选、排序、限制、去重
SELECT name, salary FROM demo_emp WHERE salary BETWEEN 12000 AND 20000 ORDER BY salary DESC;
SELECT name, hiredate FROM demo_emp ORDER BY hiredate DESC LIMIT 3 OFFSET 1;   -- 第 2~4 条
SELECT DISTINCT dept_id FROM demo_emp ORDER BY dept_id;
SELECT name, email FROM demo_emp WHERE email LIKE '%muxi.com' AND name LIKE '张%';
SELECT id, name, dept_id FROM demo_emp WHERE dept_id IN (1, 3) ORDER BY dept_id, id;

-- 5.2 NULL 的三值逻辑：NULL 参与比较结果仍是 NULL，永远不会等于任何值
SELECT name, bonus FROM demo_emp WHERE bonus IS NULL;
SELECT name, bonus FROM demo_emp WHERE bonus = NULL;    -- 返回 0 行
SELECT name, bonus FROM demo_emp WHERE bonus <=> NULL;  -- 返回与 IS NULL 同样的行

-- 5.3 聚合与分组
SELECT COUNT(*) AS 人数, ROUND(AVG(salary), 2) AS 平均月薪,
       MIN(salary) AS 最低, MAX(salary) AS 最高, SUM(salary) AS 合计
FROM demo_emp;

SELECT dept_id, COUNT(*) AS 人数, ROUND(AVG(salary),2) AS 平均月薪
FROM demo_emp
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 2 AND AVG(salary) > 15000     -- HAVING 过滤分组，WHERE 过滤行
ORDER BY 平均月薪 DESC;

-- 5.4 CASE 表达式 + GROUP_CONCAT
SELECT name, salary,
       CASE
         WHEN salary >= 20000 THEN '高薪'
         WHEN salary >= 15000 THEN '中薪'
         ELSE '起步'
       END AS 档位
FROM demo_emp
ORDER BY salary DESC;

SELECT dept_id, GROUP_CONCAT(name ORDER BY salary DESC SEPARATOR '、') AS 成员
FROM demo_emp WHERE dept_id IS NOT NULL GROUP BY dept_id;

-- 5.5 JSON 字段（MySQL 5.7+）
SELECT name, profile->>'$.skills' AS skills
FROM demo_emp
WHERE JSON_CONTAINS(profile->'$.skills', '"Go"');

-- 5.6 日期计算
SELECT name, hiredate, TIMESTAMPDIFF(YEAR, hiredate, CURDATE()) AS 工龄,
       DATE_FORMAT(hiredate, '%Y年%m月') AS 入职月份
FROM demo_emp ORDER BY 工龄 DESC;


-- ============================================================================
-- 6. 查询：表连接
-- ============================================================================

-- 6.1 内连接：只留两边都匹配的行
SELECT e.name AS 员工, d.name AS 部门, e.salary
FROM demo_emp e
INNER JOIN demo_dept d ON d.id = e.dept_id
ORDER BY d.id, e.salary DESC;

-- 6.2 左连接：保留左表全部行（dept_id 为 NULL 的员工也会出现）
SELECT e.name AS 员工, d.name AS 部门
FROM demo_emp e
LEFT JOIN demo_dept d ON d.id = e.dept_id
ORDER BY e.id;

-- 6.3 右连接 = 左右调换的左连接
SELECT e.name AS 员工, d.name AS 部门, d.city
FROM demo_emp e
RIGHT JOIN demo_dept d ON d.id = e.dept_id
ORDER BY d.id;

-- 6.4 找出没有员工的部门（反连接）
SELECT d.name AS 空部门
FROM demo_dept d
LEFT JOIN demo_emp e ON e.dept_id = d.id
WHERE e.id IS NULL;

-- 6.5 三表连接
SELECT e.name AS 员工, c.name AS 课程, s.score AS 成绩
FROM demo_score s
JOIN demo_emp e    ON e.id = s.student_id
JOIN demo_course c ON c.id = s.course_id
ORDER BY e.id, c.id;

-- 6.6 自连接：员工与他的上级
SELECT e.name AS 员工, IFNULL(m.name, '（无上级）') AS 上级
FROM demo_emp e
LEFT JOIN demo_emp m ON m.id = e.manager_id
ORDER BY e.id;

-- 6.7 交叉连接（笛卡尔积）：5 部门 × 4 课程 = 20 行
SELECT COUNT(*) AS 笛卡尔积行数 FROM demo_dept CROSS JOIN demo_course;

-- 6.8 全外连接：MySQL 没有 FULL JOIN，用 LEFT UNION RIGHT 模拟
SELECT e.name AS 员工, d.name AS 部门
FROM demo_emp e LEFT JOIN demo_dept d ON d.id = e.dept_id
UNION
SELECT e.name, d.name
FROM demo_emp e RIGHT JOIN demo_dept d ON d.id = e.dept_id;

-- 6.9 ON 与 WHERE 的区别（LEFT JOIN 时最关键）
-- 条件写在 ON：先连接再筛，左表行全部保留
SELECT e.name, d.name AS 部门
FROM demo_emp e LEFT JOIN demo_dept d ON d.id = e.dept_id AND d.city = '上海';
-- 条件写在 WHERE：连接后再过滤，等于把左连接退化成内连接
SELECT e.name, d.name AS 部门
FROM demo_emp e LEFT JOIN demo_dept d ON d.id = e.dept_id WHERE d.city = '上海';


-- ============================================================================
-- 7. 子查询
-- ============================================================================

-- 7.1 标量子查询：比平均工资高的人
SELECT name, salary
FROM demo_emp
WHERE salary > (SELECT AVG(salary) FROM demo_emp)
ORDER BY salary DESC;

-- 7.2 IN 子查询：有成绩 >= 90 的课程
SELECT name FROM demo_course
WHERE id IN (SELECT course_id FROM demo_score WHERE score >= 90);

-- 7.3 EXISTS：至少有一门课 80 分以上的员工
SELECT e.name
FROM demo_emp e
WHERE EXISTS (SELECT 1 FROM demo_score s WHERE s.student_id = e.id AND s.score >= 80);

-- 7.4 派生表（FROM 里的子查询）
SELECT d.name AS 部门, t.平均月薪
FROM (
  SELECT dept_id, AVG(salary) AS 平均月薪
  FROM demo_emp WHERE dept_id IS NOT NULL
  GROUP BY dept_id
) t
JOIN demo_dept d ON d.id = t.dept_id
ORDER BY t.平均月薪 DESC;

-- 7.5 相关子查询：每个部门工资最高的人
SELECT e.name, e.dept_id, e.salary
FROM demo_emp e
WHERE e.salary = (
  SELECT MAX(x.salary) FROM demo_emp x WHERE x.dept_id = e.dept_id
) AND e.dept_id IS NOT NULL;


-- ============================================================================
-- 8. 窗口函数（MySQL 8.0+）：不减少行数的聚合
-- ============================================================================

SELECT
  name,
  dept_id,
  salary,
  ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS 部门内序号,
  RANK()       OVER (PARTITION BY dept_id ORDER BY salary DESC) AS 部门内排名,
  SUM(salary)  OVER (PARTITION BY dept_id)                      AS 部门总薪,
  ROUND(salary / SUM(salary) OVER (PARTITION BY dept_id) * 100, 1) AS 占部门比例,
  SUM(salary)  OVER (ORDER BY id)                                AS 累计薪水
FROM demo_emp
WHERE dept_id IS NOT NULL;

-- 取每个部门工资第一的人（窗口函数包一层）
SELECT 部门, 员工, 月薪
FROM (
  SELECT d.name AS 部门, e.name AS 员工, e.salary AS 月薪,
         ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rn
  FROM demo_emp e JOIN demo_dept d ON d.id = e.dept_id
) t
WHERE rn = 1;


-- ============================================================================
-- 9. CTE（WITH）：让复杂查询分步可读；RECURSIVE 可做树形展开
-- ============================================================================

WITH dept_stat AS (
  SELECT dept_id, COUNT(*) AS 人数, AVG(salary) AS 平均月薪
  FROM demo_emp WHERE dept_id IS NOT NULL GROUP BY dept_id
)
SELECT d.name AS 部门, s.人数, ROUND(s.平均月薪, 2) AS 平均月薪
FROM dept_stat s JOIN demo_dept d ON d.id = s.dept_id
ORDER BY s.平均月薪 DESC;

-- 递归 CTE：从老板往下展开汇报关系
WITH RECURSIVE org AS (
  SELECT id, name, manager_id, 0 AS depth
  FROM demo_emp WHERE manager_id IS NULL
  UNION ALL
  SELECT e.id, e.name, e.manager_id, o.depth + 1
  FROM demo_emp e JOIN org o ON e.manager_id = o.id
)
SELECT CONCAT(REPEAT('    ', depth), name) AS 组织架构
FROM org ORDER BY depth, id;


-- ============================================================================
-- 10. 视图
-- ============================================================================

CREATE OR REPLACE VIEW demo_v_emp_salary AS
SELECT e.id, e.name, d.name AS dept_name, e.salary,
       CASE WHEN e.salary >= 20000 THEN '高' ELSE '普通' END AS salary_level
FROM demo_emp e LEFT JOIN demo_dept d ON d.id = e.dept_id;

SELECT * FROM demo_v_emp_salary ORDER BY salary DESC;
SELECT dept_name, COUNT(*) AS 人数, ROUND(AVG(salary),2) AS 平均
FROM demo_v_emp_salary GROUP BY dept_name;


-- ============================================================================
-- 11. 事务与锁
-- ============================================================================

START TRANSACTION;
UPDATE demo_emp SET salary = salary + 1000 WHERE id = 1;   -- 第一步
SAVEPOINT after_first;
UPDATE demo_emp SET salary = salary + 1000 WHERE id = 2;   -- 第二步
ROLLBACK TO SAVEPOINT after_first;                          -- 只撤销第二步
COMMIT;

SELECT id, name, salary FROM demo_emp WHERE id IN (1, 2);

-- 行锁：事务内 SELECT ... FOR UPDATE 锁住该行，别人改不了
START TRANSACTION;
SELECT id, salary FROM demo_emp WHERE id = 3 FOR UPDATE;
UPDATE demo_emp SET salary = salary + 500 WHERE id = 3;
COMMIT;

-- 默认隔离级别（MySQL 默认 REPEATABLE-READ）
SELECT @@transaction_isolation;


-- ============================================================================
-- 12. 执行计划与性能
-- ============================================================================

EXPLAIN SELECT * FROM demo_emp WHERE dept_id = 1;                     -- 走 idx_emp_dept
EXPLAIN SELECT * FROM demo_emp WHERE salary > 15000 ORDER BY salary;  -- range
EXPLAIN SELECT * FROM demo_emp WHERE name LIKE '%伟';                 -- ALL，全表扫描

ANALYZE TABLE demo_emp;   -- 更新统计信息，优化器据此选索引


-- ============================================================================
-- 13. 常用管理语句
-- ============================================================================

SHOW DATABASES;
SHOW TABLES;
SHOW INDEX FROM demo_emp;
SELECT COUNT(*) AS 员工数, COUNT(bonus) AS 有奖金的员工数 FROM demo_emp;  -- COUNT(列) 忽略 NULL
SELECT @@version, @@character_set_database, @@collation_database, NOW();


-- ============================================================================
-- 14. 数据类型速查（纯注释，不执行）
-- ============================================================================
-- 整数    TINYINT(1字节) SMALLINT(2) MEDIUMINT(3) INT(4) BIGINT(8)，可加 UNSIGNED / ZEROFILL
--         BOOL / BOOLEAN 是 TINYINT(1) 的别名
-- 定点    DECIMAL(p,s) / NUMERIC —— 金额、价格、余额必须用它，不要用 FLOAT
-- 浮点    FLOAT(4字节单精度) DOUBLE(8字节双精度)，REAL 默认等于 DOUBLE
-- 位      BIT(1..64)
-- 字符    CHAR(n) 定长（最多 255）  VARCHAR(n) 变长（最多 65535 字节）
--         BINARY(n) / VARBINARY(n) 二进制；TEXT 64KB / MEDIUMTEXT 16MB / LONGTEXT 4GB
--         BLOB 与 TEXT 同量级，但按二进制比较
-- 枚举    ENUM('男','女') 只能取其一；SET('a','b') 可取多个
-- 时间    DATE 日期 / TIME 时间 / DATETIME 日期时间（不带时区）
--         TIMESTAMP 以 UTC 存储、随会话时区转换 / YEAR 年份
-- JSON    JSON（5.7+），支持 -> 与 ->> 取值、JSON_TABLE 展开
-- 空间    GEOMETRY / POINT / LINESTRING / POLYGON
-- 选型    钱用 DECIMAL；开关用 TINYINT(1)；状态用 TINYINT 或 ENUM
--         中文一律 utf8mb4（不要用 utf8）；跨时区用 TIMESTAMP，本地业务时间用 DATETIME
--         定长用 CHAR，变长用 VARCHAR；大文本用 TEXT 不要用 VARCHAR


-- ============================================================================
-- 15. 数据库与表管理
-- ============================================================================

CREATE DATABASE IF NOT EXISTS demo_db2 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
ALTER DATABASE demo_db2 CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
DROP DATABASE IF EXISTS demo_db2;

CREATE TABLE demo_copy LIKE demo_emp;                                  -- 只复制结构
CREATE TABLE demo_select AS SELECT id, name FROM demo_emp WHERE 1 = 0; -- 结构 + 数据
CREATE TEMPORARY TABLE demo_tmp (id INT PRIMARY KEY, v VARCHAR(10));   -- 临时表，会话结束自动丢
INSERT INTO demo_tmp VALUES (1, 'a'), (2, 'b');
SELECT * FROM demo_tmp;
DROP TEMPORARY TABLE demo_tmp;

RENAME TABLE demo_copy TO demo_copy2;        -- 一次多张：RENAME TABLE a TO b, c TO d;
DROP TABLE demo_copy2;
DROP TABLE demo_select;

SHOW CREATE TABLE demo_emp;
DESCRIBE demo_emp;


-- ============================================================================
-- 16. 索引
-- ============================================================================

CREATE INDEX idx_dept_city ON demo_dept (city);
CREATE UNIQUE INDEX uk_dept_budget ON demo_dept (budget);
CREATE INDEX idx_emp_dept_salary ON demo_emp (dept_id, salary DESC);   -- 8.0 支持降序索引
CREATE FULLTEXT INDEX ft_emp_name ON demo_emp (name);

SHOW INDEX FROM demo_emp;
SELECT name FROM demo_emp WHERE MATCH (name) AGAINST ('张伟');          -- 全文检索

SELECT * FROM demo_emp USE INDEX (idx_emp_dept) WHERE dept_id = 1;     -- 建议用哪个索引
SELECT * FROM demo_emp FORCE INDEX (idx_emp_salary) WHERE salary > 15000;  -- 强制使用

ALTER TABLE demo_emp ALTER INDEX idx_emp_dept_salary INVISIBLE;        -- 8.0 不可见索引
ALTER TABLE demo_emp ALTER INDEX idx_emp_dept_salary VISIBLE;

DROP INDEX ft_emp_name ON demo_emp;
DROP INDEX idx_emp_dept_salary ON demo_emp;
DROP INDEX idx_dept_city ON demo_dept;
DROP INDEX uk_dept_budget ON demo_dept;


-- ============================================================================
-- 17. 视图
-- ============================================================================

CREATE OR REPLACE VIEW demo_v_high AS
SELECT id, name, dept_id, salary
FROM demo_emp
WHERE salary >= 15000
WITH CHECK OPTION;                       -- 通过视图写入的数据必须满足视图条件

SELECT * FROM demo_v_high ORDER BY salary DESC;
UPDATE demo_v_high SET salary = salary + 100 WHERE id = 1;   -- 满足条件，可以改
-- UPDATE demo_v_high SET salary = 1000 WHERE id = 1;        -- 会报 CHECK OPTION 错误

DROP VIEW demo_v_high;


-- ============================================================================
-- 18. 触发器
-- ============================================================================

CREATE TABLE IF NOT EXISTS demo_log (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  msg        VARCHAR(255)    NOT NULL,
  created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TRIGGER IF EXISTS demo_trg_bi;
CREATE TRIGGER demo_trg_bi BEFORE INSERT ON demo_dept
FOR EACH ROW SET NEW.name = TRIM(NEW.name);          -- 单语句触发器不需要 DELIMITER

DROP TRIGGER IF EXISTS demo_trg_au;
CREATE TRIGGER demo_trg_au AFTER UPDATE ON demo_emp
FOR EACH ROW INSERT INTO demo_log (msg) VALUES (CONCAT('emp ', NEW.id, ' 工资变为 ', NEW.salary));

UPDATE demo_emp SET salary = salary + 1 WHERE id = 1;   -- 会触发上面的 AFTER UPDATE
SELECT * FROM demo_log ORDER BY id DESC LIMIT 3;

SHOW TRIGGERS;
DROP TRIGGER IF EXISTS demo_trg_bi;
DROP TRIGGER IF EXISTS demo_trg_au;


-- ============================================================================
-- 19. 存储过程、自定义函数、事件
-- ============================================================================

DROP PROCEDURE IF EXISTS demo_p_double;
CREATE PROCEDURE demo_p_double (IN x INT, OUT y INT) SET y = x * 2;   -- 单语句体
CALL demo_p_double(21, @y);
SELECT @y AS 两倍;

DROP PROCEDURE IF EXISTS demo_p_list;
CREATE PROCEDURE demo_p_list (IN min_salary DECIMAL(10,2))
SELECT name, salary FROM demo_emp WHERE salary >= min_salary ORDER BY salary DESC;
CALL demo_p_list(18000);

-- 多语句过程要用 DELIMITER 包起来（多数 GUI 客户端能识别 DELIMITER 指令）：
-- DELIMITER $$
-- CREATE PROCEDURE demo_p_loop(n INT)
-- BEGIN
--   DECLARE i INT DEFAULT 1;
--   WHILE i <= n DO
--     INSERT INTO demo_log (msg) VALUES (CONCAT('loop ', i));
--     SET i = i + 1;
--   END WHILE;
-- END$$
-- DELIMITER ;

-- 自定义函数：开启 binlog 时要先允许创建（否则报 1418）：
-- SET GLOBAL log_bin_trust_function_creators = 1;
-- CREATE FUNCTION demo_f_tax (salary DECIMAL(10,2))
--   RETURNS DECIMAL(10,2) DETERMINISTIC
--   RETURN ROUND(salary * 0.1, 2);
-- SELECT name, salary, demo_f_tax(salary) AS tax FROM demo_emp;

SET GLOBAL event_scheduler = ON;                     -- 事件调度器，需 SUPER 权限
DROP EVENT IF EXISTS demo_ev_purge;
CREATE EVENT demo_ev_purge
  ON SCHEDULE EVERY 1 DAY
  STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
  DO DELETE FROM demo_log WHERE created_at < NOW() - INTERVAL 30 DAY;
SHOW EVENTS;
ALTER EVENT demo_ev_purge DISABLE;                   -- 也能 ENABLE / ON COMPLETION PRESERVE
DROP EVENT IF EXISTS demo_ev_purge;

DROP PROCEDURE IF EXISTS demo_p_double;
DROP PROCEDURE IF EXISTS demo_p_list;


-- ============================================================================
-- 20. 用户、角色与权限（DCL）
-- ============================================================================

CREATE USER IF NOT EXISTS 'demo_user'@'localhost' IDENTIFIED BY 'Demo#2026Pass';
GRANT SELECT, INSERT ON db_test.demo_emp TO 'demo_user'@'localhost';
SHOW GRANTS FOR 'demo_user'@'localhost';
REVOKE INSERT ON db_test.demo_emp FROM 'demo_user'@'localhost';

CREATE ROLE IF NOT EXISTS 'demo_role';
GRANT SELECT ON db_test.* TO 'demo_role';
GRANT 'demo_role' TO 'demo_user'@'localhost';         -- 把角色授予用户
SET DEFAULT ROLE ALL TO 'demo_user'@'localhost';
SHOW GRANTS FOR 'demo_user'@'localhost';

DROP USER IF EXISTS 'demo_user'@'localhost';
DROP ROLE IF EXISTS 'demo_role';


-- ============================================================================
-- 21. DML 全语法
-- ============================================================================

-- INSERT 的四种写法
INSERT INTO demo_dept (name) VALUES ('临时组A');
INSERT INTO demo_dept SET name = '临时组B', city = '长沙';
INSERT INTO demo_dept (name, city) SELECT CONCAT(name, '-副'), city FROM demo_dept WHERE name = '测试组';
INSERT IGNORE INTO demo_dept (name) VALUES ('后端组');          -- 唯一键冲突时忽略
SHOW WARNINGS;

REPLACE INTO demo_dept (id, name, city) VALUES (99, '替换组', '广州');  -- 存在则先删后插
SELECT * FROM demo_dept ORDER BY id;

-- UPDATE：带 ORDER BY / LIMIT、多表连接
UPDATE demo_emp SET bonus = bonus + 100 ORDER BY salary DESC LIMIT 2;
UPDATE demo_emp e JOIN demo_dept d ON d.id = e.dept_id SET e.bonus = 0 WHERE d.city = '上海';

-- DELETE：带 ORDER BY / LIMIT、多表删除
DELETE FROM demo_dept WHERE name LIKE '临时组%' ORDER BY id LIMIT 1;
DELETE e FROM demo_emp e JOIN demo_dept d ON d.id = e.dept_id WHERE d.name = '替换组';

-- TRUNCATE：清空表并重置自增（DDL，不能回滚，也不能带 WHERE）
CREATE TABLE IF NOT EXISTS demo_trunc (id INT AUTO_INCREMENT PRIMARY KEY, v VARCHAR(10));
INSERT INTO demo_trunc (v) VALUES ('a'), ('b');
TRUNCATE TABLE demo_trunc;
DROP TABLE demo_trunc;

-- LOAD DATA 批量导入（需 local_infile=ON，路径受 secure_file_priv 限制）
-- LOAD DATA LOCAL INFILE 'D:/tmp/emp.csv'
-- INTO TABLE demo_emp FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n'
-- IGNORE 1 LINES (name, email, salary);


-- ============================================================================
-- 22. SELECT 全语法与集合运算
-- ============================================================================

-- 子句书写顺序（执行顺序是 FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT）：
-- SELECT [DISTINCT] 列表 FROM 表 [JOIN 表 ON 条件] [WHERE 条件]
--   [GROUP BY 列 [WITH ROLLUP]] [HAVING 条件] [WINDOW 名 AS (...)]
--   [ORDER BY 列] [LIMIT n [OFFSET m] | LIMIT m, n] [FOR UPDATE | FOR SHARE]

SELECT DISTINCT dept_id FROM demo_emp WHERE dept_id IS NOT NULL ORDER BY dept_id;

SELECT dept_id, level, COUNT(*) AS 人数, SUM(salary) AS 合计
FROM demo_emp
WHERE dept_id IS NOT NULL
GROUP BY dept_id, level WITH ROLLUP            -- 多出小计与总计行
ORDER BY dept_id, level;

SELECT COUNT(*) AS 总数 FROM demo_emp HAVING COUNT(*) > 0;   -- HAVING 可以不带 GROUP BY

SELECT name, level FROM demo_emp ORDER BY FIELD(level, '初级', '中级', '高级', '专家'), name;

SELECT name, salary FROM demo_emp ORDER BY salary DESC LIMIT 3, 2;   -- 从第 4 行起取 2 行

-- 行构造器比较
SELECT * FROM demo_emp WHERE (dept_id, level) IN ((1, '高级'), (2, '初级'));

-- 子查询比较量词
SELECT name FROM demo_emp WHERE salary > ALL (SELECT salary FROM demo_emp WHERE dept_id = 3);
SELECT name FROM demo_emp WHERE salary > ANY (SELECT salary FROM demo_emp WHERE dept_id = 3);

-- LATERAL 派生表（8.0.14+）：右侧子查询可以引用左侧的列
SELECT e.name, d.name AS dept
FROM demo_emp e,
LATERAL (SELECT name FROM demo_dept dd WHERE dd.id = e.dept_id) d;

-- 集合运算
SELECT 1 AS a, 'x' AS b UNION ALL SELECT 2, 'y';       -- 不去重、字段数相同
SELECT id FROM demo_emp INTERSECT SELECT student_id FROM demo_score;  -- 8.0.31+ 交集
SELECT id FROM demo_emp EXCEPT SELECT student_id FROM demo_score;     -- 8.0.31+ 差集

-- 其它写法
TABLE demo_dept LIMIT 3;                                -- 8.0.19+，等价 SELECT * FROM demo_dept
VALUES ROW(1, 'a'), ROW(2, 'b');                        -- 8.0.19+ 直接构造结果集
SELECT name, salary INTO @name1, @salary1 FROM demo_emp WHERE id = 1;
SELECT @name1 AS 名字, @salary1 AS 工资;


-- ============================================================================
-- 23. 函数大全（每个 SELECT 都可单独执行）
-- ============================================================================

-- 字符串
SELECT CONCAT('a', 'b', 'c'), CONCAT_WS('-', '2026', '12', '03');
SELECT SUBSTRING('abcdef', 2, 3), LEFT('abcdef', 3), RIGHT('abcdef', 2), SUBSTRING_INDEX('a.b.c', '.', 2);
SELECT LENGTH('中文'), CHAR_LENGTH('中文'), UPPER('go'), LOWER('GO');
SELECT TRIM('  x  '), LTRIM('  x'), RTRIM('x  '), REPLACE('a-b-c', '-', '+');
SELECT LOCATE('bc', 'abcd'), INSTR('abcd', 'bc'), LPAD('7', 3, '0'), RPAD('7', 3, '0');
SELECT REPEAT('ab', 3), REVERSE('abc'), FORMAT(1234567.891, 2), ELT(2, 'a', 'b', 'c'), FIELD('b', 'a', 'b', 'c');
SELECT REGEXP_LIKE('abc123', '[0-9]+'), REGEXP_REPLACE('a1b2', '[0-9]', '#'), REGEXP_SUBSTR('abc123', '[0-9]+');

-- 数值
SELECT ABS(-3), ROUND(3.14159, 2), CEIL(3.1), FLOOR(3.9), TRUNCATE(3.14159, 2);
SELECT MOD(10, 3), POW(2, 10), SQRT(16), SIGN(-5), GREATEST(1, 9, 5), LEAST(1, 9, 5), RAND();

-- 日期时间
SELECT NOW(), CURDATE(), CURTIME(), YEAR(NOW()), MONTH(NOW()), DAY(NOW()), DAYOFWEEK(NOW());
SELECT DATE_ADD(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 1 MONTH), DATEDIFF('2026-12-31', '2026-01-01');
SELECT TIMESTAMPDIFF(YEAR, '2019-03-01', CURDATE()), DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s');
SELECT STR_TO_DATE('2026-12-03', '%Y-%m-%d'), UNIX_TIMESTAMP(), FROM_UNIXTIME(UNIX_TIMESTAMP());
SELECT LAST_DAY(CURDATE()), EXTRACT(YEAR FROM NOW()), EXTRACT(MONTH FROM NOW()), TIME_TO_SEC('01:30:00');

-- 控制流
SELECT IF(1 > 0, 'yes', 'no'), IFNULL(NULL, '默认值'), NULLIF(1, 1), COALESCE(NULL, NULL, 3);
SELECT CASE 2 WHEN 1 THEN 'one' WHEN 2 THEN 'two' ELSE 'other' END;

-- 类型转换
SELECT CAST('123' AS SIGNED), CAST(12.5 AS DECIMAL(5,1)), CONVERT('abc' USING utf8mb4), CAST(NOW() AS DATE);

-- 聚合
SELECT COUNT(*), COUNT(bonus), SUM(salary), AVG(salary), MIN(salary), MAX(salary) FROM demo_emp;
SELECT GROUP_CONCAT(name ORDER BY id SEPARATOR ',') FROM demo_emp;
SELECT STDDEV(salary), VARIANCE(salary), BIT_AND(id), BIT_OR(id), BIT_XOR(id) FROM demo_emp;
SELECT JSON_ARRAYAGG(name), JSON_OBJECTAGG(id, name) FROM demo_emp WHERE id <= 3;

-- JSON
SELECT JSON_OBJECT('a', 1, 'b', 'x'), JSON_ARRAY(1, 2, 3);
SELECT JSON_VALID('{"a":1}'), JSON_TYPE(profile), JSON_KEYS(profile), JSON_LENGTH(profile->'$.skills')
FROM demo_emp WHERE id = 1;
SELECT JSON_EXTRACT(profile, '$.skills[0]'), profile->'$.skills[0]', profile->>'$.skills[0]'
FROM demo_emp WHERE id = 1;
SELECT JSON_CONTAINS(profile->'$.skills', '"Go"') FROM demo_emp WHERE id = 1;

-- JSON_TABLE：把 JSON 数组展开成行
SELECT e.name, jt.skill
FROM demo_emp e,
JSON_TABLE(e.profile, '$.skills[*]' COLUMNS (skill VARCHAR(32) PATH '$')) AS jt
WHERE e.id = 1;

-- 加密与 UUID
SELECT MD5('abc'), SHA2('abc', 256), UUID();

-- 信息函数
SELECT DATABASE(), USER(), CURRENT_USER(), VERSION(), CONNECTION_ID(), LAST_INSERT_ID(), ROW_COUNT();


-- ============================================================================
-- 24. 事务与锁
-- ============================================================================

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT @@transaction_isolation;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

START TRANSACTION;
INSERT INTO demo_log (msg) VALUES ('事务开始');
SAVEPOINT s1;
UPDATE demo_emp SET salary = salary + 100 WHERE id = 2;
ROLLBACK TO SAVEPOINT s1;
COMMIT;

SELECT id, salary FROM demo_emp WHERE id = 3 FOR SHARE;          -- 共享锁
SELECT id, salary FROM demo_emp WHERE id = 3 FOR UPDATE;         -- 排他锁
SELECT id FROM demo_emp WHERE id > 1 FOR UPDATE SKIP LOCKED;     -- 跳过已被锁的行
SELECT id FROM demo_emp WHERE id > 1 FOR UPDATE NOWAIT;          -- 锁不到立即报错

LOCK TABLES demo_dept READ, demo_emp READ;
SELECT COUNT(*) FROM demo_dept;
UNLOCK TABLES;

SELECT GET_LOCK('demo_lock', 5) AS 拿到锁;
SELECT IS_USED_LOCK('demo_lock') AS 锁的持有者;
SELECT RELEASE_LOCK('demo_lock') AS 已释放;


-- ============================================================================
-- 25. 管理与诊断
-- ============================================================================

SHOW STATUS LIKE 'Threads_connected';
SHOW VARIABLES LIKE 'max_connections';
SHOW VARIABLES LIKE 'character_set%';
SHOW PROCESSLIST;
SHOW TABLE STATUS LIKE 'demo_emp';
SHOW ENGINES;
SHOW CHARACTER SET;
SHOW COLLATION LIKE 'utf8mb4%';

EXPLAIN FORMAT = JSON SELECT * FROM demo_emp WHERE dept_id = 1;
EXPLAIN ANALYZE SELECT * FROM demo_emp WHERE salary > 15000;      -- 8.0.18+

ANALYZE TABLE demo_emp;
CHECK TABLE demo_emp;
OPTIMIZE TABLE demo_emp;
SHOW WARNINGS;

SELECT table_name, engine, table_rows, data_length
FROM information_schema.tables WHERE table_schema = 'db_test';

SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'db_test' AND table_name = 'demo_emp'
ORDER BY ordinal_position;

SET @x = 100;
SELECT @x;
SELECT @@sql_mode;


-- ============================================================================
-- 26. 导入导出（这些是命令行操作，写在注释里备查）
-- ============================================================================
-- 导出整库：  mysqldump -uroot -p --databases db_test > db_test_backup.sql
-- 导出单表：  mysqldump -uroot -p db_test demo_emp > demo_emp.sql
-- 带条件：    mysqldump -uroot -p db_test demo_emp --where="salary > 15000" > demo_emp_part.sql
-- 只导结构：  mysqldump -uroot -p --no-data db_test > db_test_schema.sql
-- 导入：      mysql -uroot -p db_test < db_test_backup.sql
-- 导出 CSV：  SELECT * FROM demo_emp INTO OUTFILE 'D:/tmp/emp.csv'
--             FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';


-- ============================================================================
-- 27. 清理（需要时取消注释重跑）
-- ============================================================================
-- DROP EVENT     IF EXISTS demo_ev_purge;
-- DROP TRIGGER   IF EXISTS demo_trg_bi;
-- DROP TRIGGER   IF EXISTS demo_trg_au;
-- DROP PROCEDURE IF EXISTS demo_p_double;
-- DROP PROCEDURE IF EXISTS demo_p_list;
-- DROP USER      IF EXISTS 'demo_user'@'localhost';
-- DROP ROLE      IF EXISTS 'demo_role';
-- DROP VIEW      IF EXISTS demo_v_emp_salary;
-- DROP VIEW      IF EXISTS demo_v_high;
-- DROP TABLE IF EXISTS demo_log;
-- DROP TABLE IF EXISTS demo_score;
-- DROP TABLE IF EXISTS demo_course;
-- DROP TABLE IF EXISTS demo_emp_bak;
-- DROP TABLE IF EXISTS demo_emp;
-- DROP TABLE IF EXISTS demo_dept;


解释代码