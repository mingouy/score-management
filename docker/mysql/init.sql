-- ============================================
-- Score Management System - Database Init
-- ============================================

CREATE DATABASE IF NOT EXISTS score_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
use score_management;
SET NAMES utf8mb4;
-- ============= 1. 建表语句 =============
-- 用户表（三类角色共用）
CREATE TABLE IF NOT EXISTS sys_user (
                          id INT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
                          username VARCHAR(30) NOT NULL COMMENT '账号/工号/学号',
                          password VARCHAR(100) NOT NULL COMMENT '密码',
                          name VARCHAR(20) NOT NULL COMMENT '真实姓名',
                          role TINYINT NOT NULL COMMENT '角色：1-管理员 2-教师 3-学生',
                          status TINYINT DEFAULT 1 COMMENT '状态：1-正常 0-禁用',
                          deleted TINYINT DEFAULT 0 COMMENT '逻辑删除',
                          create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
                          update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
, UNIQUE KEY uk_username_deleted (username, deleted)
) COMMENT '系统用户表';

-- 学院表
CREATE TABLE IF NOT EXISTS college (
                         id INT PRIMARY KEY AUTO_INCREMENT,
                         college_name VARCHAR(50) NOT NULL UNIQUE COMMENT '学院名称',
                         deleted TINYINT DEFAULT 0
) COMMENT '学院表';

-- 专业表
CREATE TABLE IF NOT EXISTS major (
                       id INT PRIMARY KEY AUTO_INCREMENT,
                       major_name VARCHAR(50) NOT NULL COMMENT '专业名称',
                       college_id INT NOT NULL COMMENT '所属学院ID',
                       deleted TINYINT DEFAULT 0,
                       FOREIGN KEY (college_id) REFERENCES college(id)
) COMMENT '专业表';

-- 班级表
CREATE TABLE IF NOT EXISTS clazz (
                       id INT PRIMARY KEY AUTO_INCREMENT,
                       clazz_name VARCHAR(30) NOT NULL COMMENT '班级名称',
                       major_id INT NOT NULL COMMENT '所属专业ID',
                       deleted TINYINT DEFAULT 0,
                       FOREIGN KEY (major_id) REFERENCES major(id)
) COMMENT '班级表';

-- 学生信息表（关联用户表）
CREATE TABLE IF NOT EXISTS student_info (
                              id INT PRIMARY KEY AUTO_INCREMENT,
                              user_id INT NOT NULL COMMENT '关联用户ID',
                              clazz_id INT NOT NULL COMMENT '班级ID',
                              student_no VARCHAR(20) NOT NULL COMMENT '学号',
                              gender VARCHAR(4) COMMENT '性别',
                              enrollment_year INT COMMENT '入学年份',
                              deleted TINYINT DEFAULT 0,
                              FOREIGN KEY (user_id) REFERENCES sys_user(id),
                              FOREIGN KEY (clazz_id) REFERENCES clazz(id)
, INDEX idx_user_id (user_id),
  UNIQUE KEY uk_user_id_deleted (user_id, deleted),
  UNIQUE KEY uk_student_no_deleted (student_no, deleted)
) COMMENT '学生信息表';

-- 课程表
CREATE TABLE IF NOT EXISTS course (
                        id INT PRIMARY KEY AUTO_INCREMENT,
                        course_name VARCHAR(50) NOT NULL COMMENT '课程名称',
                        course_no VARCHAR(20) UNIQUE COMMENT '课程编号',
                        major_id INT COMMENT '所属专业ID',
                        credit DECIMAL(3,1) NOT NULL COMMENT '学分',
                        deleted TINYINT DEFAULT 0,
                        FOREIGN KEY (major_id) REFERENCES major(id)
) COMMENT '课程表';

-- 学期表
CREATE TABLE IF NOT EXISTS semester (
                          id INT PRIMARY KEY AUTO_INCREMENT,
                          semester_name VARCHAR(30) NOT NULL UNIQUE COMMENT '学期名称',
                          status TINYINT DEFAULT 0 COMMENT '状态：0-未开始 1-进行中 2-已结束',
                          deleted TINYINT DEFAULT 0
) COMMENT '学期表';

-- 授课关联表（教师-课程-班级-学期）
CREATE TABLE IF NOT EXISTS teacher_course (
                                id INT PRIMARY KEY AUTO_INCREMENT,
                                teacher_id INT NOT NULL COMMENT '教师用户ID',
                                course_id INT NOT NULL COMMENT '课程ID',
                                clazz_id INT NOT NULL COMMENT '班级ID',
                                semester_id INT NOT NULL COMMENT '学期ID',
                                deleted TINYINT DEFAULT 0,
                                FOREIGN KEY (teacher_id) REFERENCES sys_user(id),
                                FOREIGN KEY (course_id) REFERENCES course(id),
                                FOREIGN KEY (clazz_id) REFERENCES clazz(id),
                                FOREIGN KEY (semester_id) REFERENCES semester(id)
) COMMENT '教师授课表';

-- 成绩表
CREATE TABLE IF NOT EXISTS student_score (
                               id INT PRIMARY KEY AUTO_INCREMENT,
                               student_id INT NOT NULL COMMENT '学生用户ID',
                               course_id INT NOT NULL COMMENT '课程ID',
                               semester_id INT NOT NULL COMMENT '学期ID',
                               teacher_id INT NOT NULL COMMENT '授课教师ID',
                               usual_score DECIMAL(5,1) COMMENT '平时成绩',
                               exam_score DECIMAL(5,1) COMMENT '考试成绩',
                               total_score DECIMAL(5,1) COMMENT '总评成绩',
                               status TINYINT DEFAULT 0 COMMENT '状态：0-暂存 1-已提交',
                               deleted TINYINT DEFAULT 0,
                               FOREIGN KEY (student_id) REFERENCES sys_user(id),
                               FOREIGN KEY (course_id) REFERENCES course(id),
                               FOREIGN KEY (semester_id) REFERENCES semester(id),
                               FOREIGN KEY (teacher_id) REFERENCES sys_user(id)
) COMMENT '学生成绩表';

-- 成绩申诉表
CREATE TABLE IF NOT EXISTS score_appeal (
                              id INT PRIMARY KEY AUTO_INCREMENT,
                              student_id INT NOT NULL COMMENT '申诉学生ID',
                              score_id INT NOT NULL COMMENT '对应成绩ID',
                              reason VARCHAR(200) NOT NULL COMMENT '申诉理由',
                              status TINYINT DEFAULT 0 COMMENT '状态：0-待处理 1-已通过 2-已驳回',
                              reply VARCHAR(200) COMMENT '处理回复',
                              create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
                              FOREIGN KEY (student_id) REFERENCES sys_user(id),
                              FOREIGN KEY (score_id) REFERENCES student_score(id)
) COMMENT '成绩申诉表';

-- ============= 2. 测试数据插入 =============
-- 2.1 学院数据（6个学院）
INSERT INTO college (college_name) VALUES
                                       ('计算机与信息工程学院'),
                                       ('商学院'),
                                       ('外国语学院'),
                                       ('数学与统计学院'),
                                       ('电子信息工程学院'),
                                       ('人文与社会科学学院');

-- 2.2 专业数据（21个专业）
INSERT INTO major (major_name, college_id) VALUES
                                               ('软件工程', 1),
                                               ('计算机科学与技术', 1),
                                               ('数据科学与大数据技术', 1),
                                               ('人工智能', 1),
                                               ('网络空间安全', 1),
                                               ('工商管理', 2),
                                               ('金融学', 2),
                                               ('会计学', 2),
                                               ('市场营销', 2),
                                               ('英语', 3),
                                               ('日语', 3),
                                               ('法语', 3),
                                               ('数学与应用数学', 4),
                                               ('统计学', 4),
                                               ('信息与计算科学', 4),
                                               ('电子信息工程', 5),
                                               ('通信工程', 5),
                                               ('自动化', 5),
                                               ('汉语言文学', 6),
                                               ('法学', 6),
                                               ('行政管理', 6);

-- 2.3 班级数据（26个班级）
INSERT INTO clazz (clazz_name, major_id) VALUES
                                             ('软工2401班', 1), ('软工2402班', 1),
                                             ('计科2401班', 2), ('计科2402班', 2),
                                             ('数科2401班', 3), ('数科2402班', 3),
                                             ('人工智能2401班', 4), ('人工智能2402班', 4),
                                             ('网络空间安全2401班', 5),
                                             ('工商管理2401班', 6), ('工商管理2402班', 6),
                                             ('金融学2401班', 7),
                                             ('会计学2401班', 8),
                                             ('市场营销2401班', 9),
                                             ('英语2401班', 10),
                                             ('日语2401班', 11),
                                             ('法语2401班', 12),
                                             ('数学与应用数学2401班', 13),
                                             ('统计学2401班', 14),
                                             ('信息与计算科学2401班', 15),
                                             ('电子信息工程2401班', 16),
                                             ('通信工程2401班', 17),
                                             ('自动化2401班', 18),
                                             ('汉语言文学2401班', 19),
                                             ('法学2401班', 20),
                                             ('行政管理2401班', 21);

-- 2.4 学期数据（4个学期）
INSERT INTO semester (semester_name, status) VALUES
                                                 ('2023-2024学年第一学期', 2),
                                                 ('2023-2024学年第二学期', 2),
                                                 ('2024-2025学年第一学期', 2),
                                                 ('2024-2025学年第二学期', 1);

-- 2.5 课程数据（约50门课程，关联专业）
-- 计算机学院课程
INSERT INTO course (course_name, course_no, major_id, credit) VALUES
                                                                  ('Java程序设计', 'CS1001', (SELECT id FROM major WHERE major_name='计算机科学与技术'), 4.0),
                                                                  ('数据结构', 'CS1002', (SELECT id FROM major WHERE major_name='计算机科学与技术'), 3.5),
                                                                  ('算法设计与分析', 'CS1006', (SELECT id FROM major WHERE major_name='计算机科学与技术'), 3.5),
                                                                  ('计算机网络', 'CS1004', (SELECT id FROM major WHERE major_name='软件工程'), 3.0),
                                                                  ('软件工程导论', 'SE1001', (SELECT id FROM major WHERE major_name='软件工程'), 3.0),
                                                                  ('需求工程', 'SE1002', (SELECT id FROM major WHERE major_name='软件工程'), 3.0),
                                                                  ('软件测试', 'SE1003', (SELECT id FROM major WHERE major_name='软件工程'), 3.0),
                                                                  ('数据库原理', 'CS1005', (SELECT id FROM major WHERE major_name='数据科学与大数据技术'), 3.5),
                                                                  ('大数据技术', 'DS101', (SELECT id FROM major WHERE major_name='数据科学与大数据技术'), 3.5),
                                                                  ('数据挖掘', 'DS102', (SELECT id FROM major WHERE major_name='数据科学与大数据技术'), 3.0),
                                                                  ('机器学习', 'AI101', (SELECT id FROM major WHERE major_name='人工智能'), 4.0),
                                                                  ('深度学习', 'AI102', (SELECT id FROM major WHERE major_name='人工智能'), 4.0),
                                                                  ('自然语言处理', 'AI103', (SELECT id FROM major WHERE major_name='人工智能'), 3.0),
                                                                  ('密码学', 'NS101', (SELECT id FROM major WHERE major_name='网络空间安全'), 3.5),
                                                                  ('网络安全技术', 'NS102', (SELECT id FROM major WHERE major_name='网络空间安全'), 3.5),
                                                                  ('系统安全', 'NS103', (SELECT id FROM major WHERE major_name='网络空间安全'), 3.0),
-- 商学院课程
                                                                  ('管理学原理', 'BA101', (SELECT id FROM major WHERE major_name='工商管理'), 3.0),
                                                                  ('组织行为学', 'BA102', (SELECT id FROM major WHERE major_name='工商管理'), 3.0),
                                                                  ('人力资源管理', 'BA103', (SELECT id FROM major WHERE major_name='工商管理'), 3.0),
                                                                  ('金融学原理', 'FI101', (SELECT id FROM major WHERE major_name='金融学'), 3.5),
                                                                  ('投资学', 'FI102', (SELECT id FROM major WHERE major_name='金融学'), 3.0),
                                                                  ('基础会计学', 'AC101', (SELECT id FROM major WHERE major_name='会计学'), 4.0),
                                                                  ('中级财务会计', 'AC102', (SELECT id FROM major WHERE major_name='会计学'), 4.0),
                                                                  ('市场营销学', 'MK101', (SELECT id FROM major WHERE major_name='市场营销'), 3.0),
                                                                  ('消费者行为学', 'MK102', (SELECT id FROM major WHERE major_name='市场营销'), 3.0),
-- 外国语学院课程
                                                                  ('综合英语', 'EN2001', (SELECT id FROM major WHERE major_name='英语'), 4.0),
                                                                  ('英语写作', 'EN2002', (SELECT id FROM major WHERE major_name='英语'), 3.0),
                                                                  ('翻译理论与实践', 'EN2003', (SELECT id FROM major WHERE major_name='英语'), 3.5),
-- 数学学院课程
                                                                  ('数学分析', 'MA2001', (SELECT id FROM major WHERE major_name='数学与应用数学'), 5.0),
                                                                  ('高等代数', 'MA2002', (SELECT id FROM major WHERE major_name='数学与应用数学'), 5.0),
-- 电子学院课程
                                                                  ('电路分析', 'EE101', (SELECT id FROM major WHERE major_name='电子信息工程'), 4.0),
                                                                  ('模拟电子技术', 'EE102', (SELECT id FROM major WHERE major_name='电子信息工程'), 4.0),
                                                                  ('数字电子技术', 'EE103', (SELECT id FROM major WHERE major_name='电子信息工程'), 4.0),
                                                                  ('信号与系统', 'EE104', (SELECT id FROM major WHERE major_name='电子信息工程'), 3.5),
                                                                  ('通信原理', 'CE101', (SELECT id FROM major WHERE major_name='通信工程'), 4.0),
                                                                  ('数字通信', 'CE102', (SELECT id FROM major WHERE major_name='通信工程'), 3.5),
                                                                  ('自动控制原理', 'AU101', (SELECT id FROM major WHERE major_name='自动化'), 4.0),
                                                                  ('传感器技术', 'AU102', (SELECT id FROM major WHERE major_name='自动化'), 3.0),
-- 人文学院课程
                                                                  ('古代汉语', 'CH101', (SELECT id FROM major WHERE major_name='汉语言文学'), 4.0),
                                                                  ('现代汉语', 'CH102', (SELECT id FROM major WHERE major_name='汉语言文学'), 3.0),
                                                                  ('中国古代文学', 'CH103', (SELECT id FROM major WHERE major_name='汉语言文学'), 4.0),
                                                                  ('法理学', 'LA101', (SELECT id FROM major WHERE major_name='法学'), 4.0),
                                                                  ('宪法学', 'LA102', (SELECT id FROM major WHERE major_name='法学'), 3.0),
                                                                  ('刑法学', 'LA103', (SELECT id FROM major WHERE major_name='法学'), 4.0),
                                                                  ('公共管理学', 'PA101', (SELECT id FROM major WHERE major_name='行政管理'), 3.0),
                                                                  ('公共政策学', 'PA102', (SELECT id FROM major WHERE major_name='行政管理'), 3.0),
-- 公共课（不属于特定专业）
                                                                  ('操作系统', 'CS1003', NULL, 3.0),
                                                                  ('高等数学', 'MA1001', NULL, 4.0),
                                                                  ('大学英语', 'EN1001', NULL, 3.0),
                                                                  ('离散数学', 'MA1002', NULL, 3.0);

-- 2.6 系统用户账号（管理员2个、教师2个、学生100个，密码统一加密后为123456）
-- 管理员账号
INSERT INTO sys_user (username, password, name, role, status) VALUES
                                                                  ('admin', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '系统管理员', 1, 1),
                                                                  ('admin02', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '教务管理员', 1, 1);

-- 教师账号
INSERT INTO sys_user (username, password, name, role, status) VALUES
                                                                  ('teacher01', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '张建国', 2, 1),
                                                                  ('teacher02', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '李美玲', 2, 1),
                                                                  ('teacher03', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '王丽蓉', 2, 1),
                                                                  ('teacher04', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '陈志远', 2, 1),
                                                                  ('teacher05', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '刘芳', 2, 1),
                                                                  ('teacher06', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '赵明', 2, 1),
                                                                  ('teacher07', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '孙小红', 2, 1),
                                                                  ('teacher08', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '周伟', 2, 1),
                                                                  ('teacher09', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '吴静', 2, 1),
                                                                  ('teacher10', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '郑强', 2, 1);

-- 批量生成200个学生账号（202400001~202400200）
WITH RECURSIVE numbers(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 200
)
INSERT INTO sys_user (username, password, name, role, status)
SELECT
    CONCAT('2024', LPAD(n, 5, '0')),
    '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2',
    CONCAT('学生', n),
    3,
    1
FROM numbers n
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.username = CONCAT('2024', LPAD(n, 5, '0')));

-- 生成学生信息（分配到26个班）
WITH RECURSIVE numbers(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 200
)
INSERT INTO student_info (user_id, clazz_id, student_no, gender, enrollment_year)
SELECT
    u.id,
    CASE
        WHEN n.n <= 8 THEN (SELECT id FROM clazz WHERE clazz_name='软工2401班')
        WHEN n.n <= 16 THEN (SELECT id FROM clazz WHERE clazz_name='软工2402班')
        WHEN n.n <= 24 THEN (SELECT id FROM clazz WHERE clazz_name='计科2401班')
        WHEN n.n <= 32 THEN (SELECT id FROM clazz WHERE clazz_name='计科2402班')
        WHEN n.n <= 40 THEN (SELECT id FROM clazz WHERE clazz_name='数科2401班')
        WHEN n.n <= 48 THEN (SELECT id FROM clazz WHERE clazz_name='数科2402班')
        WHEN n.n <= 56 THEN (SELECT id FROM clazz WHERE clazz_name='人工智能2401班')
        WHEN n.n <= 64 THEN (SELECT id FROM clazz WHERE clazz_name='人工智能2402班')
        WHEN n.n <= 72 THEN (SELECT id FROM clazz WHERE clazz_name='网络空间安全2401班')
        WHEN n.n <= 80 THEN (SELECT id FROM clazz WHERE clazz_name='工商管理2401班')
        WHEN n.n <= 88 THEN (SELECT id FROM clazz WHERE clazz_name='工商管理2402班')
        WHEN n.n <= 96 THEN (SELECT id FROM clazz WHERE clazz_name='金融学2401班')
        WHEN n.n <= 104 THEN (SELECT id FROM clazz WHERE clazz_name='会计学2401班')
        WHEN n.n <= 112 THEN (SELECT id FROM clazz WHERE clazz_name='市场营销2401班')
        WHEN n.n <= 120 THEN (SELECT id FROM clazz WHERE clazz_name='英语2401班')
        WHEN n.n <= 128 THEN (SELECT id FROM clazz WHERE clazz_name='日语2401班')
        WHEN n.n <= 136 THEN (SELECT id FROM clazz WHERE clazz_name='法语2401班')
        WHEN n.n <= 144 THEN (SELECT id FROM clazz WHERE clazz_name='数学与应用数学2401班')
        WHEN n.n <= 152 THEN (SELECT id FROM clazz WHERE clazz_name='统计学2401班')
        WHEN n.n <= 160 THEN (SELECT id FROM clazz WHERE clazz_name='信息与计算科学2401班')
        WHEN n.n <= 168 THEN (SELECT id FROM clazz WHERE clazz_name='电子信息工程2401班')
        WHEN n.n <= 176 THEN (SELECT id FROM clazz WHERE clazz_name='通信工程2401班')
        WHEN n.n <= 184 THEN (SELECT id FROM clazz WHERE clazz_name='自动化2401班')
        WHEN n.n <= 192 THEN (SELECT id FROM clazz WHERE clazz_name='汉语言文学2401班')
        ELSE (SELECT id FROM clazz WHERE clazz_name='法学2401班')
    END,
    u.username,
    IF(RAND() > 0.5, '男', '女'),
    2024
FROM numbers n
JOIN sys_user u ON u.username = CONCAT('2024', LPAD(n, 5, '0'))
WHERE u.role = 3
  AND NOT EXISTS (SELECT 1 FROM student_info si WHERE si.user_id = u.id);

-- 2.7 教师授课关联
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
-- 张建国(teacher01): SE课程教软工班, 公共课操作系统
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher01' AND c.course_name IN ('Java程序设计','数据结构','需求工程','软件测试')
  AND cl.clazz_name IN ('软工2401班','软工2402班')
  AND s.semester_name='2024-2025学年第一学期';
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher01' AND c.course_name='操作系统'
  AND cl.clazz_name IN ('软工2401班','软工2402班','计科2401班','计科2402班')
  AND s.semester_name='2024-2025学年第一学期';

-- 李美玲(teacher02): 数据科学课程教数科班, 公共课高等数学/离散数学教计科班
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher02' AND c.course_name IN ('数据库原理','大数据技术','数据挖掘')
  AND cl.clazz_name IN ('数科2401班','数科2402班')
  AND s.semester_name='2024-2025学年第一学期';
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher02' AND c.course_name='高等数学'
  AND cl.clazz_name IN ('计科2401班','计科2402班')
  AND s.semester_name='2024-2025学年第一学期';

-- 王丽蓉(teacher03): AI课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher03' AND c.course_no IN ('AI101','AI102','AI103')
  AND cl.clazz_name LIKE '人工智能%'
  AND s.semester_name='2024-2025学年第一学期';

-- 陈志远(teacher04): 网络空间安全课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher04' AND c.course_no IN ('NS101','NS102','NS103')
  AND cl.clazz_name='网络空间安全2401班'
  AND s.semester_name='2024-2025学年第一学期';

-- 刘芳(teacher05): 工商管理课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher05' AND c.course_no IN ('BA101','BA102','BA103')
  AND cl.clazz_name LIKE '工商管理%'
  AND s.semester_name='2024-2025学年第一学期';

-- 赵明(teacher06): 金融学/会计学
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher06' AND c.course_no IN ('FI101','FI102','AC101','AC102')
  AND cl.clazz_name IN ('金融学2401班','会计学2401班')
  AND s.semester_name='2024-2025学年第一学期';

-- 孙小红(teacher07): 英语课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher07' AND c.course_no IN ('EN2001','EN2002','EN2003')
  AND cl.clazz_name='英语2401班'
  AND s.semester_name='2024-2025学年第一学期';

-- 周伟(teacher08): 数学课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher08' AND c.course_no IN ('MA2001','MA2002')
  AND cl.clazz_name='数学与应用数学2401班'
  AND s.semester_name='2024-2025学年第一学期';

-- 吴静(teacher09): 电子课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher09' AND c.course_no IN ('EE101','EE102','EE103','EE104')
  AND cl.clazz_name='电子信息工程2401班'
  AND s.semester_name='2024-2025学年第一学期';

-- 郑强(teacher10): 法学课程
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT t.id, c.id, cl.id, s.id FROM sys_user t, course c, clazz cl, semester s
WHERE t.username='teacher10' AND c.course_no IN ('LA101','LA102','LA103')
  AND cl.clazz_name='法学2401班'
  AND s.semester_name='2024-2025学年第一学期';

-- 2.8 成绩由后端启动时自动生成（DataInitService.fillMissingScores()）
-- 无需在此插入，启动后调用 POST /api/data/init 即可补全
UPDATE sys_user SET password = '$2a$10$oARXxK.XBMtUbyrBLhVaqe2gQtiGoQRwvcDN1W5.DIIYBh9ne5pNa' WHERE username = 'admin';