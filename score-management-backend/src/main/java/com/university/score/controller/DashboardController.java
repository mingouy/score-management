package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.university.score.common.Result;
import com.university.score.entity.*;
import com.university.score.service.*;
import com.university.score.utils.UserContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/dashboard")
public class DashboardController {

    @Autowired
    private SysUserService sysUserService;
    @Autowired
    private CollegeService collegeService;
    @Autowired
    private MajorService majorService;
    @Autowired
    private ClazzService clazzService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private SemesterService semesterService;
    @Autowired
    private StudentInfoService studentInfoService;
    @Autowired
    private TeacherCourseService teacherCourseService;
    @Autowired
    private StudentScoreService studentScoreService;
    @Autowired
    private ScoreAppealService scoreAppealService;

    @GetMapping("/admin")
    public Result<Map<String, Object>> adminDashboard() {
        Map<String, Object> data = new HashMap<>();
        data.put("userCount", sysUserService.count());
        data.put("adminCount", sysUserService.lambdaQuery().eq(SysUser::getRole, 1).count());
        data.put("teacherCount", sysUserService.lambdaQuery().eq(SysUser::getRole, 2).count());
        data.put("studentCount", sysUserService.lambdaQuery().eq(SysUser::getRole, 3).count());
        data.put("collegeCount", collegeService.count());
        data.put("majorCount", majorService.count());
        data.put("clazzCount", clazzService.count());
        data.put("courseCount", courseService.count());
        data.put("semesterCount", semesterService.count());
        data.put("scoreCount", studentScoreService.count());
        data.put("pendingAppealCount", scoreAppealService.lambdaQuery().eq(ScoreAppeal::getStatus, 0).count());
        return Result.success(data);
    }

    @GetMapping("/teacher")
    public Result<Map<String, Object>> teacherDashboard() {
        Integer userId = UserContext.getUserId();
        List<TeacherCourse> courses = teacherCourseService.lambdaQuery()
                .eq(TeacherCourse::getTeacherId, userId).list();
        long courseCount = courses.stream().map(TeacherCourse::getCourseId).distinct().count();
        long classCount = courses.stream().map(TeacherCourse::getClazzId).distinct().count();
        long scoreCount = studentScoreService.lambdaQuery()
                .eq(StudentScore::getTeacherId, userId).count();
        long pendingCount = studentScoreService.lambdaQuery()
                .eq(StudentScore::getTeacherId, userId)
                .eq(StudentScore::getStatus, 0).count();
        Map<String, Object> data = new HashMap<>();
        data.put("courseCount", courseCount);
        data.put("classCount", classCount);
        data.put("scoreCount", scoreCount);
        data.put("pendingCount", pendingCount);
        return Result.success(data);
    }

    @GetMapping("/student")
    public Result<Map<String, Object>> studentDashboard() {
        Integer userId = UserContext.getUserId();
        long scoreCount = studentScoreService.lambdaQuery()
                .eq(StudentScore::getStudentId, userId)
                .eq(StudentScore::getStatus, 1).count();
        long appealCount = scoreAppealService.lambdaQuery()
                .eq(ScoreAppeal::getStudentId, userId).count();
        long pendingAppealCount = scoreAppealService.lambdaQuery()
                .eq(ScoreAppeal::getStudentId, userId)
                .eq(ScoreAppeal::getStatus, 0).count();
        Map<String, Object> data = new HashMap<>();
        data.put("scoreCount", scoreCount);
        data.put("appealCount", appealCount);
        data.put("pendingAppealCount", pendingAppealCount);
        return Result.success(data);
    }
}
