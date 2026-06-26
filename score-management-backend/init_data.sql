-- ====================================================================
-- 成绩管理系统 - 完整数据初始化脚本
-- 使用方法: mysql -u root -p score_management < init_data.sql
-- 已包含: 教师补充、授课关联、成绩数据（每班每学期至少5门课）
-- ====================================================================
USE score_management;
SET NAMES utf8mb4;

-- 先统一修复所有用户密码
UPDATE sys_user SET password = '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2';

-- ====================================================================
-- 1. 补充教师（如果不存在）
-- ====================================================================
INSERT IGNORE INTO sys_user (username, password, name, role, status) VALUES
('teacher03', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '王丽萍', 2, 1),
('teacher04', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '陈志远', 2, 1),
('teacher05', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '刘芳', 2, 1),
('teacher06', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '赵明', 2, 1),
('teacher07', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '孙小红', 2, 1);

-- ====================================================================
-- 2. 扩充授课关联（INSERT IGNORE 避免重复）
-- 确保每班每学期至少5门课
-- ====================================================================

-- 第1学期 (semester_id=1)
-- 张建国(teacher_id=3) → 软工1-2班: Java(1), 数据结构(2), 操作系统(3), 计算机网络(4), 软件工程导论(9), 算法设计(10)
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(3, 1, 1, 1), (3, 2, 1, 1), (3, 3, 1, 1), (3, 4, 1, 1), (3, 9, 1, 1), (3, 10, 1, 1),
(3, 1, 2, 1), (3, 2, 2, 1), (3, 3, 2, 1), (3, 4, 2, 1), (3, 9, 2, 1), (3, 10, 2, 1);

-- 李美玲(teacher_id=4) → 计科3-4班, 数科5-6班: 高数(6), 离散数学(8), 数据库原理(5), 算法设计(10)
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(4, 6, 3, 1), (4, 8, 3, 1), (4, 5, 3, 1), (4, 10, 3, 1),
(4, 6, 4, 1), (4, 8, 4, 1), (4, 5, 4, 1), (4, 10, 4, 1),
(4, 6, 5, 1), (4, 8, 5, 1), (4, 5, 5, 1), (4, 10, 5, 1),
(4, 6, 6, 1), (4, 8, 6, 1), (4, 5, 6, 1), (4, 10, 6, 1);

-- 王丽萍(teacher_id 自动) → 大学英语(7) 公共课 所有班级
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 7, c.id, 1
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher03' AND c.id BETWEEN 1 AND 6
AND NOT EXISTS (SELECT 1 FROM teacher_course tc WHERE tc.teacher_id = u.id AND tc.course_id = 7 AND tc.clazz_id = c.id AND tc.semester_id = 1);

-- 陈志远(teacher_id 自动) → Python(16) 数科5-6班
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 16, c.id, 1
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher04' AND c.id BETWEEN 5 AND 6
AND NOT EXISTS (SELECT 1 FROM teacher_course tc WHERE tc.teacher_id = u.id AND tc.course_id = 16 AND tc.clazz_id = c.id AND tc.semester_id = 1);

-- 第2学期 (semester_id=2)
-- 张建国 → 软工1-2班: 操作系统(3), 计算机网络(4), 软件工程导论(9), 算法设计(10), Python(16)
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(3, 3, 1, 2), (3, 4, 1, 2), (3, 9, 1, 2), (3, 10, 1, 2), (3, 16, 1, 2),
(3, 3, 2, 2), (3, 4, 2, 2), (3, 9, 2, 2), (3, 10, 2, 2), (3, 16, 2, 2);

-- 李美玲 → 计科3-4班, 数科5-6班: 数据库原理(5), 算法设计(10), 计算机网络(4)
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id) VALUES
(4, 5, 3, 2), (4, 10, 3, 2), (4, 4, 3, 2),
(4, 5, 4, 2), (4, 10, 4, 2), (4, 4, 4, 2),
(4, 6, 5, 2), (4, 10, 5, 2), (4, 4, 5, 2),
(4, 6, 6, 2), (4, 10, 6, 2), (4, 4, 6, 2);

-- 王丽萍 → 大学英语(7) 所有班级 第2学期
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 7, c.id, 2
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher03' AND c.id BETWEEN 1 AND 6
AND NOT EXISTS (SELECT 1 FROM teacher_course tc WHERE tc.teacher_id = u.id AND tc.course_id = 7 AND tc.clazz_id = c.id AND tc.semester_id = 2);

-- 陈志远 → Web(17), Python(16) 计科+数科 第2学期
INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 17, c.id, 2
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher04' AND c.id BETWEEN 3 AND 6
AND NOT EXISTS (SELECT 1 FROM teacher_course tc WHERE tc.teacher_id = u.id AND tc.course_id = 17 AND tc.clazz_id = c.id AND tc.semester_id = 2);

INSERT IGNORE INTO teacher_course (teacher_id, course_id, clazz_id, semester_id)
SELECT u.id, 16, c.id, 2
FROM sys_user u CROSS JOIN clazz c
WHERE u.username = 'teacher04' AND c.id IN (1,2,3,4)
AND NOT EXISTS (SELECT 1 FROM teacher_course tc WHERE tc.teacher_id = u.id AND tc.course_id = 16 AND tc.clazz_id = c.id AND tc.semester_id = 2);

-- ====================================================================
-- 3. 生成成绩（为所有还没有成绩的 学生+课程+学期 组合）
-- ====================================================================
INSERT IGNORE INTO student_score (student_id, course_id, semester_id, teacher_id, usual_score, exam_score, total_score, status)
SELECT si.user_id, tc.course_id, tc.semester_id, tc.teacher_id,
       ROUND(65 + RAND() * 30, 1),
       ROUND(40 + RAND() * 58, 1),
       ROUND((65 + RAND() * 30) * 0.3 + (40 + RAND() * 58) * 0.7, 1),
       1
FROM student_info si
JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
WHERE NOT EXISTS (
    SELECT 1 FROM student_score ss
    WHERE ss.student_id = si.user_id
      AND ss.course_id = tc.course_id
      AND ss.semester_id = tc.semester_id
);

-- ====================================================================
-- 4. 验证数据
-- ====================================================================
SELECT '=== DATA SUMMARY ===' as '';
SELECT CONCAT('Teachers: ', COUNT(*)) as '' FROM sys_user WHERE role = 2;
SELECT CONCAT('Teacher-Course: ', COUNT(*)) as '' FROM teacher_course;
SELECT CONCAT('Student-Scores: ', COUNT(*)) as '' FROM student_score;
SELECT CONCAT('Student 202400001 Sem1 courses: ', COUNT(DISTINCT tc.course_id)) as ''
FROM student_info si
JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
WHERE si.student_no = '202400001' AND tc.semester_id = 1;
SELECT CONCAT('Student 202400001 Sem2 courses: ', COUNT(DISTINCT tc.course_id)) as ''
FROM student_info si
JOIN teacher_course tc ON si.clazz_id = tc.clazz_id
WHERE si.student_no = '202400001' AND tc.semester_id = 2;
