USE score_management;
SET NAMES utf8mb4;

-- 1. 为商学院、外国语学院、软件工程学院添加专业
INSERT IGNORE INTO major (major_name, college_id) VALUES
('工商管理', 2),
('会计学', 2),
('英语', 3),
('日语', 3),
('软件工程(软件学院)', 4),
('人工智能', 4);

-- 2. 添加班级
INSERT IGNORE INTO clazz (clazz_name, major_id) VALUES
('工商2401班', (SELECT id FROM major WHERE major_name='工商管理')),
('会计2401班', (SELECT id FROM major WHERE major_name='会计学')),
('英语2401班', (SELECT id FROM major WHERE major_name='英语')),
('日语2401班', (SELECT id FROM major WHERE major_name='日语')),
('软工(软院)2401班', (SELECT id FROM major WHERE major_name='软件工程(软件学院)')),
('AI2401班', (SELECT id FROM major WHERE major_name='人工智能'));

-- 3. 添加课程
INSERT IGNORE INTO course (course_name, course_no, credit) VALUES
('微观经济学', 'BA1001', 3.0),
('会计学原理', 'BA1002', 3.5),
('市场营销学', 'BA1003', 3.0),
('综合英语', 'FL1001', 4.0),
('日语基础', 'FL1002', 4.0),
('Python程序设计', 'CS1007', 3.5),
('Web前端开发', 'CS1008', 3.0);

-- 4. 商学院、外国语学院、软件学院学生
DROP PROCEDURE IF EXISTS generate_new_students;
DELIMITER //
CREATE PROCEDURE generate_new_students()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE cid INT;
    DECLARE base INT;
    DECLARE sno VARCHAR(20);
    DECLARE last_names VARCHAR(200) DEFAULT '王李张刘陈杨赵黄周吴徐孙胡朱高林何郭马罗梁宋郑谢韩唐冯于董萧程曹袁邓许傅沈曾彭吕苏卢蒋蔡贾丁魏薛叶阎余潘杜戴夏钟汪田任姜范方石姚谭廖邹熊金陆郝孔白崔康毛邱秦江史顾侯邵孟龙万段雷钱汤尹黎易常武乔贺赖龚文';
    DECLARE first_names VARCHAR(200) DEFAULT '伟芳娜敏静丽强磊军洋勇艳杰娟涛明超秀兰霞平刚桂英文华健世广海子云兴良飞宇浩凯博瑞佳宁欣怡雨泽浩然子轩明辉';

    WHILE i <= 40 DO
        IF i <= 10 THEN
            SET cid = (SELECT id FROM clazz WHERE clazz_name='工商2401班');
            SET base = 141;
        ELSEIF i <= 20 THEN
            SET cid = (SELECT id FROM clazz WHERE clazz_name='会计2401班');
            SET base = 151;
        ELSEIF i <= 30 THEN
            SET cid = (SELECT id FROM clazz WHERE clazz_name='英语2401班');
            SET base = 161;
        ELSE
            SET cid = (SELECT id FROM clazz WHERE clazz_name='日语2401班');
            SET base = 171;
        END IF;
        SET sno = CONCAT('2024', LPAD(base + i, 5, '0'));
        INSERT IGNORE INTO sys_user (username, password, name, role, status)
        VALUES (sno, '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2',
                CONCAT(SUBSTRING(last_names, FLOOR(1 + RAND() * 90), 1),
                       SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1),
                       IF(RAND() > 0.5, SUBSTRING(first_names, FLOOR(1 + RAND() * 60), 1), '')),
                3, 1);
        INSERT IGNORE INTO student_info (user_id, clazz_id, student_no, gender, enrollment_year)
        VALUES (LAST_INSERT_ID(), cid, sno, IF(RAND() > 0.5, '男', '女'), 2024);
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;
CALL generate_new_students();
DROP PROCEDURE IF EXISTS generate_new_students;

-- 5. 为新班级添加授课关联 (用子查询获取正确的teacher_id)
-- teacher03(王丽萍)=大学英语 公共课
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher03' AND c.course_name='大学英语'
  AND cl.clazz_name IN ('工商2401班','会计2401班','英语2401班','日语2401班','软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher03' AND c.course_name='大学英语'
  AND cl.clazz_name IN ('工商2401班','会计2401班','英语2401班','日语2401班','软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第二学期';

-- teacher03(王丽萍)=综合英语 英语/日语班
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher03' AND c.course_name='综合英语'
  AND cl.clazz_name IN ('英语2401班','日语2401班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher03' AND c.course_name='综合英语'
  AND cl.clazz_name IN ('英语2401班','日语2401班')
  AND s.semester_name='2024-2025学年第二学期';

-- teacher04(陈志远)=Python 各新班
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher04' AND c.course_name='Python程序设计'
  AND cl.clazz_name IN ('工商2401班','会计2401班','软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher04' AND c.course_name='Python程序设计'
  AND cl.clazz_name IN ('工商2401班','会计2401班','软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第二学期';

-- teacher04(陈志远)=Web前端开发 软工(软院)+AI
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher04' AND c.course_name='Web前端开发'
  AND cl.clazz_name IN ('软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第一学期';

-- teacher04(陈志远)=计算机网络 新班
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher04' AND c.course_name='计算机网络'
  AND cl.clazz_name IN ('软工(软院)2401班','AI2401班')
  AND s.semester_name='2024-2025学年第一学期';

-- teacher05(刘芳)=商学院课程
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher05' AND c.course_name='微观经济学'
  AND cl.clazz_name IN ('工商2401班','会计2401班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher05' AND c.course_name='会计学原理'
  AND cl.clazz_name IN ('工商2401班','会计2401班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher05' AND c.course_name='市场营销学'
  AND cl.clazz_name IN ('工商2401班','会计2401班')
  AND s.semester_name='2024-2025学年第二学期';

-- teacher06(赵明)=计科/数科继续补充课程
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher06' AND c.course_name='Python程序设计'
  AND cl.clazz_name IN ('计科2401班','计科2402班')
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher06' AND c.course_name='Web前端开发'
  AND cl.clazz_name IN ('计科2401班','计科2402班')
  AND s.semester_name='2024-2025学年第二学期';

-- teacher07(孙小红)=日语基础 日语班
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher07' AND c.course_name='日语基础'
  AND cl.clazz_name='日语2401班'
  AND s.semester_name='2024-2025学年第一学期';

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, c.id, cl.id, s.id
FROM sys_user u, course c, clazz cl, semester s
WHERE u.username='teacher07' AND c.course_name='日语基础'
  AND cl.clazz_name='日语2401班'
  AND s.semester_name='2024-2025学年第二学期';

-- 6. 为新班级学生生成各学期成绩
DROP PROCEDURE IF EXISTS gen_scores;
DELIMITER //
CREATE PROCEDURE gen_scores()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE s_id INT;
    DECLARE c_id INT;
    DECLARE t_id INT;
    DECLARE sem_id INT;
    DECLARE usual DECIMAL(5,1);
    DECLARE exam DECIMAL(5,1);
    DECLARE total DECIMAL(5,1);

    DECLARE cur CURSOR FOR
        SELECT si.user_id, tc.course_id, tc.teacher_id, tc.semester_id
        FROM student_info si
        JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
        WHERE si.clazz_id > 6;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO s_id, c_id, t_id, sem_id;
        IF done THEN LEAVE read_loop; END IF;
        SET usual = ROUND(65 + RAND() * 30, 1);
        SET exam = ROUND(40 + RAND() * 58, 1);
        SET total = ROUND(usual * 0.3 + exam * 0.7, 1);
        INSERT IGNORE INTO student_score (student_id, course_id, semester_id, teacher_id, usual_score, exam_score, total_score, status)
        VALUES (s_id, c_id, sem_id, t_id, usual, exam, total, 1);
    END LOOP;
    CLOSE cur;
END //
DELIMITER ;
CALL gen_scores();
DROP PROCEDURE IF EXISTS gen_scores;

-- 7. 统计
SELECT '=== FIX SUMMARY ===' as '';
SELECT CONCAT('Majors: ', COUNT(*)) as '' FROM major;
SELECT CONCAT('Classes: ', COUNT(*)) as '' FROM clazz;
SELECT CONCAT('Courses: ', COUNT(*)) as '' FROM course;
SELECT CONCAT('Students: ', COUNT(*)) as '' FROM student_info;
SELECT CONCAT('Teacher-Courses: ', COUNT(*)) as '' FROM teacher_course;
SELECT CONCAT('Scores: ', COUNT(*)) as '' FROM student_score;
