-- ====================================================================
-- 成绩管理系统 - 数据扩充脚本
-- 使每名学生每学期至少有5门课程成绩
-- 执行方法: 先执行 Query.sql，再执行本脚本
-- ====================================================================
USE score_management;

-- 1. 扩充授课关联（仅用已存在的教师，INSERT IGNORE 避免重复）
-- 张建国(teacher_id=3)：给软工1-2班加 计算机网络(4)、软件工程导论(9)（第一学期）
-- 同时加 操作系统(3) 和 算法设计(10) 到第一学期
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
-- 软工1班 + 更多课
(3, 4, 1, 1), (3, 4, 2, 1),
(3, 9, 1, 1), (3, 9, 2, 1),
(3, 3, 1, 1), (3, 3, 2, 1),
(3, 10, 1, 1), (3, 10, 2, 1);

-- 李美玲(teacher_id=4)：给计科3-4班、数科5-6班加 数据库(5)、大学英语(7)
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(4, 5, 3, 1), (4, 5, 4, 1), (4, 5, 5, 1), (4, 5, 6, 1),
(4, 7, 3, 1), (4, 7, 4, 1), (4, 7, 5, 1), (4, 7, 6, 1),
(4, 1, 3, 1), (4, 1, 4, 1),
(4, 10, 5, 1), (4, 10, 6, 1);

-- 如果 data_supplement.sql 没执行，确保有足够教师
-- teacher03 到 teacher05 可能不存在，尝试插入（若已存在则忽略）
INSERT IGNORE INTO sys_user (username, password, name, role, status)
SELECT 'teacher03', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '王丽萍', 2, 1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'teacher03');
INSERT IGNORE INTO sys_user (username, password, name, role, status)
SELECT 'teacher04', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '陈志远', 2, 1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'teacher04');
INSERT IGNORE INTO sys_user (username, password, name, role, status)
SELECT 'teacher05', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '刘芳', 2, 1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'teacher05');

-- 新教师 추가授课 - 大学英语(7) 公共课覆盖所有班级
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 7, c.id, 1
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher03'
  AND c.id BETWEEN 1 AND 6
  AND NOT EXISTS (
    SELECT 1 FROM teacher_course tc
    WHERE tc.teacher_id = u.id AND tc.course_id = 7 AND tc.clazz_id = c.id AND tc.semester_id = 1
  );

-- 2. 生成缺少的成绩（覆盖所有 teacher_course 中还没 student_score 的）
DROP PROCEDURE IF EXISTS enrich_scores;
DELIMITER //
CREATE PROCEDURE enrich_scores()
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
        WHERE NOT EXISTS (
            SELECT 1 FROM student_score ss
            WHERE ss.student_id = si.user_id
              AND ss.course_id = tc.course_id
              AND ss.semester_id = tc.semester_id
        );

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
CALL enrich_scores();
DROP PROCEDURE IF EXISTS enrich_scores;

-- 3. 统计
SELECT CONCAT('📚 授课记录: ', (SELECT COUNT(*) FROM teacher_course), ' 条') AS '';
SELECT CONCAT('📝 成绩记录: ', (SELECT COUNT(*) FROM student_score), ' 条') AS '';
SELECT CONCAT('👨‍🏫 教师人数: ', (SELECT COUNT(*) FROM sys_user WHERE role = 2), ' 名') AS '';

-- 验证：查看学号202400001的学生有几门课
SELECT c.clazz_name, COUNT(DISTINCT tc.course_id) AS course_count
FROM student_info si
JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
JOIN clazz c ON si.clazz_id = c.id
WHERE si.student_no = '202400001' AND tc.semester_id = 1;
