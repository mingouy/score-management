package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.university.score.common.Result;
import com.university.score.entity.*;
import com.university.score.service.*;
import com.university.score.utils.UserContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/teacher")
public class TeacherController {

    @Autowired
    private TeacherCourseService teacherCourseService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private ClazzService clazzService;
    @Autowired
    private SemesterService semesterService;
    @Autowired
    private StudentInfoService studentInfoService;
    @Autowired
    private SysUserService sysUserService;
    @Autowired
    private StudentScoreService studentScoreService;

    @GetMapping("/courses")
    public Result<List<Map<String, Object>>> getMyCourses(@RequestParam(required = false) Integer semesterId) {
        Integer userId = UserContext.getUserId();
        LambdaQueryWrapper<TeacherCourse> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(TeacherCourse::getTeacherId, userId);
        if (semesterId != null) wrapper.eq(TeacherCourse::getSemesterId, semesterId);

        List<TeacherCourse> list = teacherCourseService.list(wrapper);

        // 批量收集ID
        Set<Integer> courseIds = new HashSet<>(), clazzIds = new HashSet<>(), semesterIds = new HashSet<>();
        for (TeacherCourse tc : list) {
            courseIds.add(tc.getCourseId());
            clazzIds.add(tc.getClazzId());
            semesterIds.add(tc.getSemesterId());
        }

        Map<Integer, Course> courseMap = courseIds.isEmpty() ? new HashMap<>() :
                courseService.listByIds(new ArrayList<>(courseIds))
                        .stream().collect(Collectors.toMap(Course::getId, c -> c));
        Map<Integer, Clazz> clazzMap = clazzIds.isEmpty() ? new HashMap<>() :
                clazzService.listByIds(new ArrayList<>(clazzIds))
                        .stream().collect(Collectors.toMap(Clazz::getId, c -> c));
        Map<Integer, Semester> semesterMap = semesterIds.isEmpty() ? new HashMap<>() :
                semesterService.listByIds(new ArrayList<>(semesterIds))
                        .stream().collect(Collectors.toMap(Semester::getId, s -> s));
        Map<Integer, Long> studentCountMap = clazzIds.isEmpty() ? new HashMap<>() :
                studentInfoService.list(new LambdaQueryWrapper<StudentInfo>().in(StudentInfo::getClazzId, clazzIds))
                        .stream().collect(Collectors.groupingBy(StudentInfo::getClazzId, Collectors.counting()));

        Set<String> seen = new HashSet<>();
        List<Map<String, Object>> result = new ArrayList<>();
        for (TeacherCourse tc : list) {
            String key = tc.getCourseId() + "-" + tc.getClazzId() + "-" + tc.getSemesterId();
            if (seen.contains(key)) continue;
            seen.add(key);

            Map<String, Object> map = new HashMap<>();
            map.put("id", tc.getId());
            map.put("teacherId", tc.getTeacherId());
            map.put("courseId", tc.getCourseId());
            map.put("clazzId", tc.getClazzId());
            map.put("semesterId", tc.getSemesterId());

            Course course = courseMap.get(tc.getCourseId());
            map.put("courseName", course != null ? course.getCourseName() : "");
            map.put("courseNo", course != null ? course.getCourseNo() : "");
            map.put("credit", course != null ? course.getCredit() : 0);

            Clazz clazz = clazzMap.get(tc.getClazzId());
            map.put("clazzName", clazz != null ? clazz.getClazzName() : "");

            Semester semester = semesterMap.get(tc.getSemesterId());
            map.put("semesterName", semester != null ? semester.getSemesterName() : "");

            map.put("studentCount", studentCountMap.getOrDefault(tc.getClazzId(), 0L));

            result.add(map);
        }
        return Result.success(result);
    }

    @GetMapping("/students")
    public Result<List<Map<String, Object>>> getStudents(@RequestParam Integer courseId,
                                                         @RequestParam Integer clazzId,
                                                         @RequestParam Integer semesterId) {
        Integer userId = UserContext.getUserId();

        List<StudentInfo> studentInfos = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId)
        );

        List<Map<String, Object>> result = new ArrayList<>();
        for (StudentInfo si : studentInfos) {
            Map<String, Object> map = new HashMap<>();
            map.put("studentId", si.getUserId());
            map.put("studentNo", si.getStudentNo());
            map.put("gender", si.getGender());

            SysUser user = sysUserService.getById(si.getUserId());
            map.put("name", user != null ? user.getName() : "");

            StudentScore score = studentScoreService.lambdaQuery()
                    .eq(StudentScore::getStudentId, si.getUserId())
                    .eq(StudentScore::getCourseId, courseId)
                    .eq(StudentScore::getSemesterId, semesterId)
                    .eq(StudentScore::getTeacherId, userId)
                    .one();

            if (score != null) {
                map.put("scoreId", score.getId());
                map.put("usualScore", score.getUsualScore());
                map.put("examScore", score.getExamScore());
                map.put("totalScore", score.getTotalScore());
                map.put("scoreStatus", score.getStatus());
            } else {
                map.put("scoreId", null);
                map.put("usualScore", null);
                map.put("examScore", null);
                map.put("totalScore", null);
                map.put("scoreStatus", null);
            }
            result.add(map);
        }
        return Result.success(result);
    }
}
