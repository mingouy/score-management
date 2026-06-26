package com.university.score.service;

import cn.hutool.crypto.digest.BCrypt;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.university.score.entity.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@Service
public class DataInitService {

    @Autowired private TeacherCourseService teacherCourseService;
    @Autowired private StudentScoreService studentScoreService;
    @Autowired private StudentInfoService studentInfoService;
    @Autowired private SysUserService sysUserService;
    @Autowired private CourseService courseService;
    @Autowired private ClazzService clazzService;

    /**
     * 每学期每班至少5门课，补全授课关联并生成成绩
     */
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> enrichData() {
        ensureTeachers();
        List<Clazz> clazzes = clazzService.list();
        List<Course> courses = courseService.list();
        List<SysUser> teachers = sysUserService.lambdaQuery().eq(SysUser::getRole, 2).list();

        int tcAdded = 0;
        int scoreAdded = 0;

        // 每个班级每学期需要确保至少5门课
        for (int semesterId = 1; semesterId <= 2; semesterId++) {
            for (Clazz clazz : clazzes) {
                // 当前班级当前学期已有的课程数
                long existing = teacherCourseService.lambdaQuery()
                        .eq(TeacherCourse::getClazzId, clazz.getId())
                        .eq(TeacherCourse::getSemesterId, semesterId)
                        .count();

                if (existing >= 5) continue;

                // 已有课程的ID
                List<Integer> hasCourseIds = teacherCourseService.lambdaQuery()
                        .eq(TeacherCourse::getClazzId, clazz.getId())
                        .eq(TeacherCourse::getSemesterId, semesterId)
                        .list().stream().map(TeacherCourse::getCourseId).toList();

                // 还缺几门
                long need = 5 - existing;

                for (Course course : courses) {
                    if (need <= 0) break;
                    if (hasCourseIds.contains(course.getId())) continue;

                    // 找一个可以教这门课的老师
                    SysUser teacher = findTeacherForCourse(teachers, course.getId(), clazz.getId(), semesterId);
                    if (teacher == null) continue;

                    TeacherCourse tc = new TeacherCourse();
                    tc.setTeacherId(teacher.getId());
                    tc.setCourseId(course.getId());
                    tc.setClazzId(clazz.getId());
                    tc.setSemesterId(semesterId);
                    teacherCourseService.save(tc);
                    tcAdded++;
                    need--;

                    // 为该班所有学生生成成绩
                    List<StudentInfo> students = studentInfoService.lambdaQuery()
                            .eq(StudentInfo::getClazzId, clazz.getId()).list();
                    for (StudentInfo si : students) {
                        StudentScore score = new StudentScore();
                        score.setStudentId(si.getUserId());
                        score.setCourseId(course.getId());
                        score.setSemesterId(semesterId);
                        score.setTeacherId(teacher.getId());
                        double usual = 65 + Math.random() * 30;
                        double exam = 40 + Math.random() * 58;
                        score.setUsualScore(BigDecimal.valueOf(usual).setScale(1, RoundingMode.HALF_UP));
                        score.setExamScore(BigDecimal.valueOf(exam).setScale(1, RoundingMode.HALF_UP));
                        score.setTotalScore(BigDecimal.valueOf(usual * 0.3 + exam * 0.7).setScale(1, RoundingMode.HALF_UP));
                        score.setStatus(1);
                        studentScoreService.save(score);
                        scoreAdded++;
                    }
                }
            }
        }

        Map<String, Object> result = new HashMap<>();
        result.put("tcAdded", tcAdded);
        result.put("scoreAdded", scoreAdded);
        return result;
    }

    private void ensureTeachers() {
        long count = sysUserService.lambdaQuery().eq(SysUser::getRole, 2).count();
        if (count >= 5) return;
        String[][] more = {
            {"teacher03", "王丽萍"}, {"teacher04", "陈志远"}, {"teacher05", "刘芳"},
            {"teacher06", "赵明"}, {"teacher07", "孙小红"}
        };
        for (String[] t : more) {
            if (sysUserService.lambdaQuery().eq(SysUser::getUsername, t[0]).count() > 0) continue;
            SysUser user = new SysUser();
            user.setUsername(t[0]);
            user.setPassword(BCrypt.hashpw("123456", BCrypt.gensalt()));
            user.setName(t[1]);
            user.setRole(2);
            user.setStatus(1);
            sysUserService.save(user);
        }
    }

    private SysUser findTeacherForCourse(List<SysUser> teachers, Integer courseId, Integer clazzId, Integer semesterId) {
        // 优先找已经教过这门课的老师
        for (SysUser t : teachers) {
            long count = teacherCourseService.lambdaQuery()
                    .eq(TeacherCourse::getTeacherId, t.getId())
                    .eq(TeacherCourse::getCourseId, courseId)
                    .count();
            if (count > 0) return t;
        }
        // 没有就随机分配一个
        if (!teachers.isEmpty()) {
            return teachers.get(new Random().nextInt(teachers.size()));
        }
        return null;
    }

    /**
     * 为所有已有课程的学生补全缺失的成绩
     */
    @Transactional(rollbackFor = Exception.class)
    public int fillMissingScores() {
        int added = 0;
        List<StudentInfo> allStudents = studentInfoService.list();
        List<TeacherCourse> allTc = teacherCourseService.list();

        // 按班级分组：clazzId -> List<TeacherCourse>
        Map<Integer, List<TeacherCourse>> tcByClass = new HashMap<>();
        for (TeacherCourse tc : allTc) {
            tcByClass.computeIfAbsent(tc.getClazzId(), k -> new ArrayList<>()).add(tc);
        }

        for (StudentInfo si : allStudents) {
            List<TeacherCourse> classCourses = tcByClass.get(si.getClazzId());
            if (classCourses == null) continue;

            for (TeacherCourse tc : classCourses) {
                long exist = studentScoreService.lambdaQuery()
                        .eq(StudentScore::getStudentId, si.getUserId())
                        .eq(StudentScore::getCourseId, tc.getCourseId())
                        .eq(StudentScore::getSemesterId, tc.getSemesterId())
                        .count();
                if (exist > 0) continue;

                StudentScore score = new StudentScore();
                score.setStudentId(si.getUserId());
                score.setCourseId(tc.getCourseId());
                score.setSemesterId(tc.getSemesterId());
                score.setTeacherId(tc.getTeacherId());
                double usual = 65 + Math.random() * 30;
                double exam = 40 + Math.random() * 58;
                score.setUsualScore(BigDecimal.valueOf(usual).setScale(1, RoundingMode.HALF_UP));
                score.setExamScore(BigDecimal.valueOf(exam).setScale(1, RoundingMode.HALF_UP));
                score.setTotalScore(BigDecimal.valueOf(usual * 0.3 + exam * 0.7).setScale(1, RoundingMode.HALF_UP));
                score.setStatus(1);
                studentScoreService.save(score);
                added++;
            }
        }
        return added;
    }
}
