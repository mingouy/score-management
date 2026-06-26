package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.*;
import com.university.score.service.*;
import com.university.score.utils.UserContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/score")
public class StudentScoreController {

    @Autowired
    private StudentScoreService studentScoreService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private StudentInfoService studentInfoService;
    @Autowired
    private ClazzService clazzService;
    @Autowired
    private SemesterService semesterService;
    @Autowired
    private SysUserService sysUserService;

    @GetMapping("/page")
    public Result<Page<StudentScore>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                           @RequestParam(defaultValue = "10") Integer pageSize,
                                           @RequestParam(required = false) Integer teacherId,
                                           @RequestParam(required = false) Integer courseId,
                                           @RequestParam(required = false) Integer clazzId,
                                           @RequestParam(required = false) Integer semesterId,
                                           @RequestParam(required = false) Integer status) {
        Page<StudentScore> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        if (teacherId != null) wrapper.eq(StudentScore::getTeacherId, teacherId);
        if (courseId != null) wrapper.eq(StudentScore::getCourseId, courseId);
        if (semesterId != null) wrapper.eq(StudentScore::getSemesterId, semesterId);
        if (status != null) wrapper.eq(StudentScore::getStatus, status);

        if (clazzId != null) {
            List<Integer> studentIds = studentInfoService.list(
                    new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId)
            ).stream().map(StudentInfo::getUserId).collect(Collectors.toList());
            if (!studentIds.isEmpty()) {
                wrapper.in(StudentScore::getStudentId, studentIds);
            } else {
                return Result.success(page);
            }
        }
        wrapper.orderByDesc(StudentScore::getId);
        studentScoreService.page(page, wrapper);
        return Result.success(page);
    }

    @GetMapping("/list")
    public Result<List<StudentScore>> list(@RequestParam Integer teacherId,
                                           @RequestParam Integer courseId,
                                           @RequestParam Integer clazzId,
                                           @RequestParam Integer semesterId) {
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getTeacherId, teacherId)
                .eq(StudentScore::getCourseId, courseId)
                .eq(StudentScore::getSemesterId, semesterId);

        List<Integer> studentIds = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId)
        ).stream().map(StudentInfo::getUserId).collect(Collectors.toList());
        if (!studentIds.isEmpty()) {
            wrapper.in(StudentScore::getStudentId, studentIds);
        }
        return Result.success(studentScoreService.list(wrapper));
    }

    @PostMapping("/save")
    public Result<String> save(@RequestBody(required = false) StudentScore score) {
        if (score == null) return Result.error(400, "成绩数据为空");
        if (score.getUsualScore() != null && score.getExamScore() != null) {
            BigDecimal total = score.getUsualScore().multiply(new BigDecimal("0.3"))
                    .add(score.getExamScore().multiply(new BigDecimal("0.7")))
                    .setScale(1, RoundingMode.HALF_UP);
            score.setTotalScore(total);
        }
        studentScoreService.saveOrUpdate(score);
        return Result.success();
    }

    @PostMapping("/batchSave")
    public Result<String> batchSave(@RequestBody(required = false) List<StudentScore> scores) {
        if (scores == null || scores.isEmpty()) return Result.error(400, "成绩数据为空");
        for (StudentScore score : scores) {
            if (score.getStudentId() == null || score.getCourseId() == null) continue;
            if (score.getUsualScore() != null && score.getExamScore() != null) {
                BigDecimal total = score.getUsualScore().multiply(new BigDecimal("0.3"))
                        .add(score.getExamScore().multiply(new BigDecimal("0.7")))
                        .setScale(1, RoundingMode.HALF_UP);
                score.setTotalScore(total);
            }
        }
        studentScoreService.saveOrUpdateBatch(scores);
        return Result.success();
    }

    @PutMapping("/submit")
    public Result<String> submit(@RequestParam Integer teacherId,
                                 @RequestParam Integer courseId,
                                 @RequestParam Integer clazzId,
                                 @RequestParam Integer semesterId) {
        if (teacherId == null || courseId == null || clazzId == null || semesterId == null) {
            return Result.error(400, "参数不完整");
        }
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getTeacherId, teacherId)
                .eq(StudentScore::getCourseId, courseId)
                .eq(StudentScore::getSemesterId, semesterId);

        List<StudentInfo> sis = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId));
        List<Integer> studentIds = sis.stream().map(StudentInfo::getUserId).toList();
        if (studentIds.isEmpty()) {
            return Result.error(400, "该班级没有学生");
        }
        wrapper.in(StudentScore::getStudentId, studentIds);

        StudentScore update = new StudentScore();
        update.setStatus(1);
        studentScoreService.update(update, wrapper);
        return Result.success();
    }

    @GetMapping("/allList")
    public Result<List<Map<String, Object>>> allList(@RequestParam(required = false) Integer courseId,
                                                     @RequestParam(required = false) Integer clazzId,
                                                     @RequestParam(required = false) Integer semesterId) {
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        if (courseId != null) wrapper.eq(StudentScore::getCourseId, courseId);
        if (semesterId != null) wrapper.eq(StudentScore::getSemesterId, semesterId);
        if (clazzId != null) {
            List<Integer> studentIds = studentInfoService.list(
                    new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId)
            ).stream().map(StudentInfo::getUserId).collect(Collectors.toList());
            if (!studentIds.isEmpty()) wrapper.in(StudentScore::getStudentId, studentIds);
        }
        wrapper.orderByDesc(StudentScore::getId);
        List<StudentScore> scores = studentScoreService.list(wrapper);
        if (scores.isEmpty()) return Result.success(Collections.emptyList());

        Set<Integer> studentIds = new HashSet<>();
        Set<Integer> courseIds = new HashSet<>();
        Set<Integer> semesterIds = new HashSet<>();
        Set<Integer> teacherIds = new HashSet<>();
        for (StudentScore s : scores) {
            studentIds.add(s.getStudentId());
            courseIds.add(s.getCourseId());
            semesterIds.add(s.getSemesterId());
            if (s.getTeacherId() != null) teacherIds.add(s.getTeacherId());
        }

        Map<Integer, SysUser> studentMap = sysUserService.listUsersByIdsIncludeDeleted(new ArrayList<>(studentIds))
                .stream().collect(Collectors.toMap(SysUser::getId, u -> u));
        Map<Integer, StudentInfo> siMap = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().in(StudentInfo::getUserId, studentIds)
        ).stream().collect(Collectors.toMap(StudentInfo::getUserId, si -> si));
        Map<Integer, Course> courseMap = courseService.listByIds(new ArrayList<>(courseIds))
                .stream().collect(Collectors.toMap(Course::getId, c -> c));
        Map<Integer, Semester> semesterMap = semesterService.listByIds(new ArrayList<>(semesterIds))
                .stream().collect(Collectors.toMap(Semester::getId, s -> s));
        Map<Integer, SysUser> teacherMap = teacherIds.isEmpty() ? new HashMap<>() :
                sysUserService.listByIds(new ArrayList<>(teacherIds))
                        .stream().collect(Collectors.toMap(SysUser::getId, t -> t));

        List<Map<String, Object>> result = new ArrayList<>();
        for (StudentScore s : scores) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", s.getId());
            map.put("studentId", s.getStudentId());
            SysUser student = studentMap.get(s.getStudentId());
            map.put("studentName", student != null ? student.getName() : "");
            StudentInfo si = siMap.get(s.getStudentId());
            map.put("studentNo", si != null ? si.getStudentNo() : "");
            map.put("courseId", s.getCourseId());
            Course course = courseMap.get(s.getCourseId());
            map.put("courseName", course != null ? course.getCourseName() : "");
            map.put("semesterId", s.getSemesterId());
            Semester sem = semesterMap.get(s.getSemesterId());
            map.put("semesterName", sem != null ? sem.getSemesterName() : "");
            SysUser teacher = teacherMap.get(s.getTeacherId());
            map.put("teacherName", teacher != null ? teacher.getName() : "");
            map.put("usualScore", s.getUsualScore());
            map.put("examScore", s.getExamScore());
            map.put("totalScore", s.getTotalScore());
            map.put("status", s.getStatus());
            result.add(map);
        }
        return Result.success(result);
    }

    @GetMapping("/myScores")
    public Result<List<Map<String, Object>>> myScores(@RequestParam(required = false) Integer semesterId) {
        Integer userId = UserContext.getUserId();
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getStudentId, userId);
        if (semesterId != null) wrapper.eq(StudentScore::getSemesterId, semesterId);
        wrapper.eq(StudentScore::getStatus, 1);

        List<StudentScore> scores = studentScoreService.list(wrapper);
        if (scores.isEmpty()) return Result.success(Collections.emptyList());

        Set<Integer> courseIds = new HashSet<>();
        Set<Integer> semesterIds = new HashSet<>();
        Set<Integer> teacherIds = new HashSet<>();
        for (StudentScore s : scores) {
            courseIds.add(s.getCourseId());
            semesterIds.add(s.getSemesterId());
            if (s.getTeacherId() != null) teacherIds.add(s.getTeacherId());
        }

        Map<Integer, Course> courseMap = courseService.listByIds(new ArrayList<>(courseIds))
                .stream().collect(Collectors.toMap(Course::getId, c -> c));
        Map<Integer, Semester> semesterMap = semesterService.listByIds(new ArrayList<>(semesterIds))
                .stream().collect(Collectors.toMap(Semester::getId, s -> s));
        Map<Integer, SysUser> teacherMap = teacherIds.isEmpty() ? new HashMap<>() :
                sysUserService.listByIds(new ArrayList<>(teacherIds))
                        .stream().collect(Collectors.toMap(SysUser::getId, t -> t));

        List<Map<String, Object>> result = new ArrayList<>();
        for (StudentScore s : scores) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", s.getId());
            map.put("courseId", s.getCourseId());
            Course course = courseMap.get(s.getCourseId());
            map.put("courseName", course != null ? course.getCourseName() : "");
            map.put("courseNo", course != null ? course.getCourseNo() : "");
            map.put("credit", course != null ? course.getCredit() : BigDecimal.ZERO);
            Semester sem = semesterMap.get(s.getSemesterId());
            map.put("semesterName", sem != null ? sem.getSemesterName() : "");
            SysUser teacher = teacherMap.get(s.getTeacherId());
            map.put("teacherName", teacher != null ? teacher.getName() : "");
            map.put("usualScore", s.getUsualScore());
            map.put("examScore", s.getExamScore());
            map.put("totalScore", s.getTotalScore());
            result.add(map);
        }
        return Result.success(result);
    }

    @GetMapping("/statistics")
    public Result<Map<String, Object>> statistics(@RequestParam Integer teacherId,
                                                  @RequestParam Integer courseId,
                                                  @RequestParam Integer clazzId,
                                                  @RequestParam Integer semesterId) {
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getTeacherId, teacherId)
                .eq(StudentScore::getCourseId, courseId)
                .eq(StudentScore::getSemesterId, semesterId)
                .eq(StudentScore::getStatus, 1);

        List<Integer> studentIds = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, clazzId)
        ).stream().map(StudentInfo::getUserId).collect(Collectors.toList());
        if (!studentIds.isEmpty()) {
            wrapper.in(StudentScore::getStudentId, studentIds);
        }

        List<StudentScore> scores = studentScoreService.list(wrapper);
        Map<String, Object> stats = new HashMap<>();
        if (scores.isEmpty()) {
            stats.put("avgScore", 0);
            stats.put("passCount", 0);
            stats.put("failCount", 0);
            stats.put("passRate", 0);
            stats.put("totalCount", 0);
            stats.put("distribution", new HashMap<>());
            return Result.success(stats);
        }

        double avg = scores.stream().mapToDouble(s -> s.getTotalScore() != null ? s.getTotalScore().doubleValue() : 0).average().orElse(0);
        long passCount = scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() >= 60).count();
        long failCount = scores.size() - passCount;

        Map<String, Long> dist = new LinkedHashMap<>();
        dist.put("90-100", scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() >= 90).count());
        dist.put("80-89", scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() >= 80 && s.getTotalScore().doubleValue() < 90).count());
        dist.put("70-79", scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() >= 70 && s.getTotalScore().doubleValue() < 80).count());
        dist.put("60-69", scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() >= 60 && s.getTotalScore().doubleValue() < 70).count());
        dist.put("0-59", scores.stream().filter(s -> s.getTotalScore() != null && s.getTotalScore().doubleValue() < 60).count());

        stats.put("avgScore", BigDecimal.valueOf(avg).setScale(1, RoundingMode.HALF_UP));
        stats.put("passCount", passCount);
        stats.put("failCount", failCount);
        stats.put("passRate", BigDecimal.valueOf(passCount * 100.0 / scores.size()).setScale(1, RoundingMode.HALF_UP));
        stats.put("totalCount", scores.size());
        stats.put("distribution", dist);
        return Result.success(stats);
    }

    @GetMapping("/gpa")
    public Result<Map<String, Object>> getGpa(@RequestParam(required = false) Integer semesterId) {
        Integer userId = UserContext.getUserId();
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getStudentId, userId).eq(StudentScore::getStatus, 1);
        if (semesterId != null) wrapper.eq(StudentScore::getSemesterId, semesterId);

        List<StudentScore> scores = studentScoreService.list(wrapper);
        double totalPoints = 0;
        double totalCredits = 0;

        for (StudentScore s : scores) {
            Course course = courseService.getById(s.getCourseId());
            if (course == null || s.getTotalScore() == null) continue;
            double score = s.getTotalScore().doubleValue();
            double gradePoint;
            if (score >= 90) gradePoint = 4.0;
            else if (score >= 85) gradePoint = 3.7;
            else if (score >= 82) gradePoint = 3.3;
            else if (score >= 78) gradePoint = 3.0;
            else if (score >= 75) gradePoint = 2.7;
            else if (score >= 72) gradePoint = 2.3;
            else if (score >= 68) gradePoint = 2.0;
            else if (score >= 64) gradePoint = 1.5;
            else if (score >= 60) gradePoint = 1.0;
            else gradePoint = 0;

            totalPoints += gradePoint * course.getCredit().doubleValue();
            totalCredits += course.getCredit().doubleValue();
        }

        Map<String, Object> result = new HashMap<>();
        result.put("totalCredits", BigDecimal.valueOf(totalCredits).setScale(1, RoundingMode.HALF_UP));
        result.put("gpa", totalCredits > 0 ? BigDecimal.valueOf(totalPoints / totalCredits).setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO);
        result.put("courseCount", scores.size());
        return Result.success(result);
    }

    @GetMapping("/ranking")
    public Result<Map<String, Object>> getRanking(@RequestParam(required = false) Integer semesterId) {
        Integer userId = UserContext.getUserId();
        StudentInfo myInfo = studentInfoService.getOne(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getUserId, userId)
        );
        if (myInfo == null) return Result.success(Map.of("classRank", 0, "majorRank", 0, "totalStudents", 0));

        List<StudentScore> myScores = getScoresByStudent(userId, semesterId);
        double myTotal = myScores.stream()
                .filter(s -> s.getTotalScore() != null)
                .mapToDouble(s -> s.getTotalScore().doubleValue())
                .sum();

        List<StudentInfo> classStudents = studentInfoService.list(
                new LambdaQueryWrapper<StudentInfo>().eq(StudentInfo::getClazzId, myInfo.getClazzId())
        );

        int classRank = 1;
        for (StudentInfo si : classStudents) {
            if (si.getUserId().equals(userId)) continue;
            List<StudentScore> ss = getScoresByStudent(si.getUserId(), semesterId);
            double total = ss.stream()
                    .filter(s -> s.getTotalScore() != null)
                    .mapToDouble(s -> s.getTotalScore().doubleValue())
                    .sum();
            if (total > myTotal) classRank++;
        }

        Clazz clazz = clazzService.getById(myInfo.getClazzId());
        int majorRank = 1;
        int majorTotal = 0;
        if (clazz != null) {
            List<StudentInfo> majorStudents = studentInfoService.list(
                    new LambdaQueryWrapper<StudentInfo>()
                            .inSql(StudentInfo::getClazzId, "SELECT id FROM clazz WHERE major_id = " + clazz.getMajorId())
            );
            majorTotal = majorStudents.size();
            for (StudentInfo si : majorStudents) {
                if (si.getUserId().equals(userId)) continue;
                List<StudentScore> ss = getScoresByStudent(si.getUserId(), semesterId);
                double total = ss.stream()
                        .filter(s -> s.getTotalScore() != null)
                        .mapToDouble(s -> s.getTotalScore().doubleValue())
                        .sum();
                if (total > myTotal) majorRank++;
            }
        }

        Map<String, Object> result = new HashMap<>();
        result.put("classRank", classRank);
        result.put("classTotal", classStudents.size());
        result.put("majorRank", majorRank);
        result.put("majorTotal", majorTotal);
        return Result.success(result);
    }

    private List<StudentScore> getScoresByStudent(Integer studentId, Integer semesterId) {
        LambdaQueryWrapper<StudentScore> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentScore::getStudentId, studentId).eq(StudentScore::getStatus, 1);
        if (semesterId != null) wrapper.eq(StudentScore::getSemesterId, semesterId);
        return studentScoreService.list(wrapper);
    }
}
