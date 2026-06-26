-- ====================================================================
-- 成绩管理系统 - 数据补充脚本
-- 必须先执行 Query.sql 后再执行本脚本
-- 修复问题：
-- 1. 商学院、外国语学院没有专业 → 增加专业、班级
-- 2. 只2个教师不够 → 新增3名教师
-- 3. 10门课有一半没分配教师 → 全部配齐，覆盖所有班级
-- 4. 第二学期没有成绩 → 生成第二学期成绩
-- 5. 没有申诉数据 → 预置申诉记录
-- 6. 商学院、外国语学院没有学生 → 新增40名学生
-- ====================================================================
USE score_management;

-- ====================================================================
-- 1. 商学院和外国语学院增加专业
-- ====================================================================
INSERT IGNORE INTO major (id, major_name, college_id) VALUES
(4, '工商管理', 2),
(5, '会计学', 2),
(6, '英语', 3),
(7, '日语', 3);

-- ====================================================================
-- 2. 增加班级
-- ====================================================================
INSERT IGNORE INTO clazz (id, clazz_name, major_id) VALUES
(7, '工商2401班', 4),
(8, '会计2401班', 5),
(9, '英语2401班', 6),
(10, '日语2401班', 7);

-- ====================================================================
-- 3. 增加课程
-- ====================================================================
INSERT IGNORE INTO course (id, course_name, course_no, credit) VALUES
(11, '微观经济学', 'BA1001', 3.0),
(12, '会计学原理', 'BA1002', 3.5),
(13, '市场营销学', 'BA1003', 3.0),
(14, '综合英语', 'FL1001', 4.0),
(15, '日语基础', 'FL1002', 4.0),
(16, 'Python程序设计', 'CS1007', 3.5),
(17, 'Web前端开发', 'CS1008', 3.0);

-- ====================================================================
-- 4. 新增3名教师（原学生占了5~104，教师自增id从105开始）
-- ====================================================================
INSERT INTO sys_user (username, password, name, role, status) VALUES
('teacher03', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '王丽萍', 2, 1),
('teacher04', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '陈志远', 2, 1),
('teacher05', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '刘芳', 2, 1);

-- ====================================================================
-- 5. 新学生（商学院20人 + 外国语学院20人）
-- ====================================================================
DROP PROCEDURE IF EXISTS generate_more_students;
DELIMITER //
CREATE PROCEDURE generate_more_students()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE class_id INT;
    DECLARE base_no INT;
    DECLARE student_no VARCHAR(20);
    DECLARE real_name VARCHAR(10);
    DECLARE gender VARCHAR(4);
    DECLARE last_names VARCHAR(100) DEFAULT '王李张刘陈杨赵黄周吴徐孙胡朱高林何郭马罗梁宋郑谢韩唐冯于董萧程曹袁邓许傅沈曾彭吕苏卢蒋蔡贾丁魏薛叶阎余潘杜戴夏钟汪田任姜范方石姚谭廖邹熊金陆郝孔白崔康毛邱秦江史顾侯邵孟龙万段雷钱汤尹黎易常武乔贺赖龚文';
    DECLARE first_names VARCHAR(100) DEFAULT '伟芳娜敏静丽强磊军洋勇艳杰娟涛明超秀兰霞平刚桂英文华健世广海子云兴良飞宇浩凯博瑞佳宁欣怡雨泽浩然子轩';

    WHILE i <= 20 DO
        SET class_id = CASE WHEN i <= 10 THEN 7 ELSE 8 END;
        SET base_no = 101 + i;
        SET student_no = CONCAT('2024', LPAD(base_no, 5, '0'));
        SET real_name = CONCAT(SUBSTRING(last_names, FLOOR(1 + RAND() * 90), 1), SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), IF(RAND() > 0.5, SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), ''));
        SET gender = IF(RAND() > 0.5, '男', '女');
        INSERT INTO sys_user (username, password, name, role, status)
        VALUES (student_no, '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', real_name, 3, 1);
        INSERT INTO student_info (user_id, clazz_id, student_no, gender, enrollment_year)
        VALUES (LAST_INSERT_ID(), class_id, student_no, gender, 2024);
        SET i = i + 1;
    END WHILE;

    SET i = 1;
    WHILE i <= 20 DO
        SET class_id = CASE WHEN i <= 10 THEN 9 ELSE 10 END;
        SET base_no = 121 + i;
        SET student_no = CONCAT('2024', LPAD(base_no, 5, '0'));
        SET real_name = CONCAT(SUBSTRING(last_names, FLOOR(1 + RAND() * 90), 1), SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), IF(RAND() > 0.5, SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), ''));
        SET gender = IF(RAND() > 0.5, '男', '女');
        INSERT INTO sys_user (username, password, name, role, status)
        VALUES (student_no, '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', real_name, 3, 1);
        INSERT INTO student_info (user_id, clazz_id, student_no, gender, enrollment_year)
        VALUES (LAST_INSERT_ID(), class_id, student_no, gender, 2024);
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;
CALL generate_more_students();
DROP PROCEDURE IF EXISTS generate_more_students;

-- ====================================================================
-- 6. 补全授课关联
--    注意：不要重复插入已有记录（原Query.sql已有部分）
-- ====================================================================
-- 张建国(teacher_id=3) 缺的课：
-- 第二学期 操作系统(3) 已存在，加计算机网络(4)
-- 第一学期 计算机网络(4)、软工导论(9)
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(3, 4, 1, 2), (3, 4, 2, 2),
(3, 4, 1, 1), (3, 4, 2, 1),
(3, 9, 1, 1), (3, 9, 2, 1);

-- 李美玲(teacher_id=4) 缺的课：
-- 数据库原理(5) 第一学期 带计科3-4班+数科5-6班
-- 数据库原理(5) 第二学期 带计科3-4班（算法设计(10)第二学期已存在）
-- 高数(6) 第二学期 带数科5-6班
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(4, 5, 3, 1), (4, 5, 4, 1), (4, 5, 5, 1), (4, 5, 6, 1),
(4, 5, 3, 2), (4, 5, 4, 2),
(4, 6, 5, 2), (4, 6, 6, 2);

-- 王丽萍(teacher03)：大学英语(7) 公共课 + 综合英语(14)
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(5, 7, 1, 1), (5, 7, 2, 1), (5, 7, 3, 1), (5, 7, 4, 1), (5, 7, 5, 1), (5, 7, 6, 1),
(5, 7, 1, 2), (5, 7, 2, 2), (5, 7, 3, 2), (5, 7, 4, 2), (5, 7, 5, 2), (5, 7, 6, 2),
(5, 7, 7, 2), (5, 7, 8, 2), (5, 7, 9, 2), (5, 7, 10, 2),
(5, 14, 9, 1), (5, 14, 10, 1),
(5, 14, 9, 2);

-- 陈志远(teacher04)：Python(16) + Web(17) + 计网(4) + 数据库(5)
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(6, 16, 5, 1), (6, 16, 6, 1), (6, 16, 7, 1), (6, 16, 8, 1),
(6, 17, 5, 1), (6, 17, 6, 1),
(6, 4, 5, 2), (6, 4, 6, 2),
(6, 5, 5, 2), (6, 5, 6, 2),
(6, 16, 7, 2), (6, 16, 8, 2), (6, 16, 9, 2), (6, 16, 10, 2);

-- 刘芳(teacher05)：商学院课程 + 日语基础
INSERT INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(7, 11, 7, 1), (7, 11, 8, 1),
(7, 12, 7, 1), (7, 12, 8, 1),
(7, 13, 7, 2), (7, 13, 8, 2),
(7, 9, 7, 2), (7, 9, 8, 2),
(7, 11, 9, 2), (7, 11, 10, 2),
(7, 15, 10, 1), (7, 15, 10, 2);

-- ====================================================================
-- 7. 生成缺少的成绩（第二学期 + 新课第一学期成绩）
-- ====================================================================
DROP PROCEDURE IF EXISTS generate_missing_scores;
DELIMITER //
CREATE PROCEDURE generate_missing_scores()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE s_id INT;
    DECLARE c_id INT;
    DECLARE t_id INT;
    DECLARE sem_id INT;
    DECLARE usual DECIMAL(5,1);
    DECLARE exam DECIMAL(5,1);
    DECLARE total DECIMAL(5,1);

    DECLARE score_cursor CURSOR FOR
        SELECT si.user_id, tc.course_id, tc.teacher_id, tc.semester_id
        FROM student_info si
        JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
        WHERE (tc.semester_id = 2)
           OR (tc.semester_id = 1 AND tc.course_id >= 11);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN score_cursor;
    read_loop: LOOP
        FETCH score_cursor INTO s_id, c_id, t_id, sem_id;
        IF done THEN LEAVE read_loop; END IF;

        SET usual = ROUND(65 + RAND() * 30, 1);
        SET exam = ROUND(40 + RAND() * 58, 1);
        SET total = ROUND(usual * 0.3 + exam * 0.7, 1);

        INSERT IGNORE INTO student_score (student_id, course_id, semester_id, teacher_id, usual_score, exam_score, total_score, status)
        VALUES (s_id, c_id, sem_id, t_id, usual, exam, total, 1);
    END LOOP;
    CLOSE score_cursor;
END //
DELIMITER ;
CALL generate_missing_scores();
DROP PROCEDURE IF EXISTS generate_missing_scores;

-- ====================================================================
-- 8. 预置申诉数据
-- ====================================================================
INSERT INTO score_appeal (student_id, score_id, reason, status, reply, create_time)
SELECT ss.student_id, ss.id, '我觉得我的答卷没有大问题，分数偏低，申请复核试卷。', 0, NULL,
       DATE_ADD(NOW(), INTERVAL -FLOOR(RAND() * 5) DAY)
FROM student_score ss WHERE ss.total_score < 60 AND ss.total_score > 50
ORDER BY RAND() LIMIT 3;

INSERT INTO score_appeal (student_id, score_id, reason, status, reply, create_time)
SELECT ss.student_id, ss.id, '平时作业我都有按时提交，平时成绩可能漏记了，请老师核实。', 1,
       '经核查，平时成绩中少记了一次课堂测验得分，已补加3分。',
       DATE_ADD(NOW(), INTERVAL -FLOOR(RAND() * 15 + 5) DAY)
FROM student_score ss WHERE ss.total_score >= 60 AND ss.total_score < 75
ORDER BY RAND() LIMIT 2;

INSERT INTO score_appeal (student_id, score_id, reason, status, reply, create_time)
SELECT ss.student_id, ss.id, '考试当天我身体不适，申请重新评分。', 2,
       '已查阅考场记录和试卷原件，评分无误，维持原成绩。',
       DATE_ADD(NOW(), INTERVAL -FLOOR(RAND() * 20 + 10) DAY)
FROM student_score ss WHERE ss.total_score < 60
ORDER BY RAND() LIMIT 2;

-- ====================================================================
-- 9. 统一所有账号密码为123456的BCrypt哈希
-- ====================================================================
UPDATE sys_user SET password = '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2';

-- ====================================================================
SELECT '' AS '';
SELECT '============= 数据补充完成 =============' AS '结果';
SELECT CONCAT('教师: ', (SELECT COUNT(*) FROM sys_user WHERE role = 2), ' 名') AS '';
SELECT CONCAT('学生: ', (SELECT COUNT(*) FROM sys_user WHERE role = 3), ' 名') AS '';
SELECT CONCAT('课程: ', (SELECT COUNT(*) FROM course), ' 门') AS '';
SELECT CONCAT('班级: ', (SELECT COUNT(*) FROM clazz), ' 个') AS '';
SELECT CONCAT('成绩: ', (SELECT COUNT(*) FROM student_score), ' 条') AS '';
SELECT CONCAT('申诉: ', (SELECT COUNT(*) FROM score_appeal), ' 条') AS '';
SELECT '=========================================' AS '';
