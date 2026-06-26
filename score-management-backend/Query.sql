CREATE DATABASE score_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
use score_management;
-- ============= 1. 建表语句 =============
-- 用户表（三类角色共用）
CREATE TABLE sys_user (
                          id INT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
                          username VARCHAR(30) NOT NULL UNIQUE COMMENT '账号/工号/学号',
                          password VARCHAR(100) NOT NULL COMMENT '密码',
                          name VARCHAR(20) NOT NULL COMMENT '真实姓名',
                          role TINYINT NOT NULL COMMENT '角色：1-管理员 2-教师 3-学生',
                          status TINYINT DEFAULT 1 COMMENT '状态：1-正常 0-禁用',
                          deleted TINYINT DEFAULT 0 COMMENT '逻辑删除',
                          create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
                          update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) COMMENT '系统用户表';

-- 学院表
CREATE TABLE college (
                         id INT PRIMARY KEY AUTO_INCREMENT,
                         college_name VARCHAR(50) NOT NULL UNIQUE COMMENT '学院名称',
                         deleted TINYINT DEFAULT 0
) COMMENT '学院表';

-- 专业表
CREATE TABLE major (
                       id INT PRIMARY KEY AUTO_INCREMENT,
                       major_name VARCHAR(50) NOT NULL COMMENT '专业名称',
                       college_id INT NOT NULL COMMENT '所属学院ID',
                       deleted TINYINT DEFAULT 0,
                       FOREIGN KEY (college_id) REFERENCES college(id)
) COMMENT '专业表';

-- 班级表
CREATE TABLE clazz (
                       id INT PRIMARY KEY AUTO_INCREMENT,
                       clazz_name VARCHAR(30) NOT NULL COMMENT '班级名称',
                       major_id INT NOT NULL COMMENT '所属专业ID',
                       deleted TINYINT DEFAULT 0,
                       FOREIGN KEY (major_id) REFERENCES major(id)
) COMMENT '班级表';

-- 学生信息表（关联用户表）
CREATE TABLE student_info (
                              id INT PRIMARY KEY AUTO_INCREMENT,
                              user_id INT NOT NULL UNIQUE COMMENT '关联用户ID',
                              clazz_id INT NOT NULL COMMENT '班级ID',
                              student_no VARCHAR(20) NOT NULL UNIQUE COMMENT '学号',
                              gender VARCHAR(4) COMMENT '性别',
                              enrollment_year INT COMMENT '入学年份',
                              deleted TINYINT DEFAULT 0,
                              FOREIGN KEY (user_id) REFERENCES sys_user(id),
                              FOREIGN KEY (clazz_id) REFERENCES clazz(id)
) COMMENT '学生信息表';

-- 课程表
CREATE TABLE course (
                        id INT PRIMARY KEY AUTO_INCREMENT,
                        course_name VARCHAR(50) NOT NULL COMMENT '课程名称',
                        course_no VARCHAR(20) UNIQUE COMMENT '课程编号',
                        credit DECIMAL(3,1) NOT NULL COMMENT '学分',
                        deleted TINYINT DEFAULT 0
) COMMENT '课程表';

-- 学期表
CREATE TABLE semester (
                          id INT PRIMARY KEY AUTO_INCREMENT,
                          semester_name VARCHAR(30) NOT NULL UNIQUE COMMENT '学期名称',
                          status TINYINT DEFAULT 0 COMMENT '状态：0-未开始 1-进行中 2-已结束',
                          deleted TINYINT DEFAULT 0
) COMMENT '学期表';

-- 授课关联表（教师-课程-班级-学期）
CREATE TABLE teacher_course (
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
CREATE TABLE student_score (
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
CREATE TABLE score_appeal (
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
-- 2.1 学院数据
INSERT INTO college (college_name) VALUES
                                       ('计算机与信息工程学院'),
                                       ('商学院'),
                                       ('外国语学院');

-- 2.2 专业数据（3个专业）
INSERT INTO major (major_name, college_id) VALUES
                                               ('软件工程', 1),
                                               ('计算机科学与技术', 1),
                                               ('数据科学与大数据技术', 1);

-- 2.3 班级数据（6个班级，每个专业2个班）
INSERT INTO clazz (clazz_name, major_id) VALUES
                                             ('软工2401班', 1),
                                             ('软工2402班', 1),
                                             ('计科2401班', 2),
                                             ('计科2402班', 2),
                                             ('数科2401班', 3),
                                             ('数科2402班', 3);

-- 2.4 学期数据（2个学期）
INSERT INTO semester (semester_name, status) VALUES
                                                 ('2024-2025学年第一学期', 2),
                                                 ('2024-2025学年第二学期', 1);

-- 2.5 课程数据（10门课程）
INSERT INTO course (course_name, course_no, credit) VALUES
                                                        ('Java程序设计', 'CS1001', 4.0),
                                                        ('数据结构', 'CS1002', 3.5),
                                                        ('操作系统', 'CS1003', 3.0),
                                                        ('计算机网络', 'CS1004', 3.0),
                                                        ('数据库原理', 'CS1005', 3.5),
                                                        ('高等数学', 'MA1001', 4.0),
                                                        ('大学英语', 'EN1001', 3.0),
                                                        ('离散数学', 'MA1002', 3.0),
                                                        ('软件工程导论', 'SE1001', 3.0),
                                                        ('算法设计与分析', 'CS1006', 3.5);

-- 2.6 系统用户账号（管理员2个、教师2个、学生100个，密码统一加密后为123456）
-- 管理员账号
INSERT INTO sys_user (username, password, name, role, status) VALUES
                                                                  ('admin', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '系统管理员', 1, 1),
                                                                  ('admin02', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '教务管理员', 1, 1);

-- 教师账号
INSERT INTO sys_user (username, password, name, role, status) VALUES
                                                                  ('teacher01', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '张建国', 2, 1),
                                                                  ('teacher02', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '李美玲', 2, 1);

-- 批量生成100个学生账号（密码均为123456）
-- 先生成用户表数据
DROP PROCEDURE IF EXISTS generate_students;
DELIMITER //
CREATE PROCEDURE generate_students()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE class_id INT;
    DECLARE student_no VARCHAR(20);
    DECLARE user_name VARCHAR(20);
    DECLARE real_name VARCHAR(10);
    DECLARE gender VARCHAR(4);
    DECLARE last_names VARCHAR(100) DEFAULT '王李张刘陈杨赵黄周吴徐孙胡朱高林何郭马罗梁宋郑谢韩唐冯于董萧程曹袁邓许傅沈曾彭吕苏卢蒋蔡贾丁魏薛叶阎余潘杜戴夏钟汪田任姜范方石姚谭廖邹熊金陆郝孔白崔康毛邱秦江史顾侯邵孟龙万段雷钱汤尹黎易常武乔贺赖龚文';
    DECLARE first_names VARCHAR(100) DEFAULT '伟芳娜敏静丽强磊军洋勇艳杰娟涛明超秀兰霞平刚桂英文华健世广海子云兴良飞宇浩凯博瑞佳宁欣怡雨泽浩然子轩';

    WHILE i <= 100 DO
            -- 分配班级：1-17班1，18-34班2，35-51班3，52-68班4，69-84班5，85-100班6
            SET class_id = CASE
                               WHEN i <= 17 THEN 1
                               WHEN i <= 34 THEN 2
                               WHEN i <= 51 THEN 3
                               WHEN i <= 68 THEN 4
                               WHEN i <= 84 THEN 5
                               ELSE 6
                END;

            SET student_no = CONCAT('2024', LPAD(i, 5, '0'));
            SET user_name = student_no;

            -- 随机生成姓名
            SET real_name = CONCAT(
                    SUBSTRING(last_names, FLOOR(1 + RAND() * 90), 1),
                    SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1),
                    IF(RAND() > 0.5, SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), '')
                            );

            SET gender = IF(RAND() > 0.5, '男', '女');

            -- 插入用户表
            INSERT INTO sys_user (username, password, name, role, status)
            VALUES (user_name, '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', real_name, 3, 1);

            -- 插入学生信息表
            INSERT INTO student_info (user_id, clazz_id, student_no, gender, enrollment_year)
            VALUES (LAST_INSERT_ID(), class_id, student_no, gender, 2024);

            SET i = i + 1;
        END WHILE;
END //
DELIMITER ;
CALL generate_students();
DROP PROCEDURE IF EXISTS generate_students;

-- 2.7 教师授课关联
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
-- 张建国老师：第一学期 Java、数据结构，带软工2个班
(3, 1, 1, 1),
(3, 1, 2, 1),
(3, 2, 1, 1),
(3, 2, 2, 1),
-- 张建国老师：第二学期 操作系统
(3, 3, 1, 2),
(3, 3, 2, 2),
-- 李美玲老师：第一学期 高数、离散数学，带计科、数科4个班
(4, 6, 3, 1),
(4, 6, 4, 1),
(4, 6, 5, 1),
(4, 6, 6, 1),
(4, 8, 3, 1),
(4, 8, 4, 1),
-- 李美玲老师：第二学期 算法设计
(4, 10, 3, 2),
(4, 10, 4, 2);

-- 2.8 批量生成成绩数据（第一学期所有课程，覆盖全分数段）
DROP PROCEDURE IF EXISTS generate_scores;
DELIMITER //
CREATE PROCEDURE generate_scores()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE s_id INT;
    DECLARE c_id INT;
    DECLARE t_id INT;
    DECLARE sem_id INT DEFAULT 1;
    DECLARE usual DECIMAL(5,1);
    DECLARE exam DECIMAL(5,1);
    DECLARE total DECIMAL(5,1);

    -- 游标：遍历所有学生+授课关联
    DECLARE score_cursor CURSOR FOR
        SELECT si.user_id, tc.course_id, tc.teacher_id
        FROM student_info si
                 JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
        WHERE tc.semester_id = 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN score_cursor;
    read_loop: LOOP
        FETCH score_cursor INTO s_id, c_id, t_id;
        IF done THEN LEAVE read_loop; END IF;

        -- 随机生成成绩：平时分70-95，考试分45-98，总评=平时*0.3 + 考试*0.7
        SET usual = ROUND(70 + RAND() * 25, 1);
        SET exam = ROUND(45 + RAND() * 53, 1);
        SET total = ROUND(usual * 0.3 + exam * 0.7, 1);

        INSERT INTO student_score (student_id, course_id, semester_id, teacher_id, usual_score, exam_score, total_score, status)
        VALUES (s_id, c_id, sem_id, t_id, usual, exam, total, 1);
    END LOOP;
    CLOSE score_cursor;
END //
DELIMITER ;
CALL generate_scores();
DROP PROCEDURE IF EXISTS generate_scores;
UPDATE sys_user SET password = '$2a$10$oARXxK.XBMtUbyrBLhVaqe2gQtiGoQRwvcDN1W5.DIIYBh9ne5pNa' WHERE username = 'admin';