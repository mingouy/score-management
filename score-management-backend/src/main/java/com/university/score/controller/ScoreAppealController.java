package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.*;
import com.university.score.service.*;
import com.university.score.utils.UserContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/appeal")
public class ScoreAppealController {

    @Autowired
    private ScoreAppealService scoreAppealService;
    @Autowired
    private StudentScoreService studentScoreService;
    @Autowired
    private CourseService courseService;
    @Autowired
    private SysUserService sysUserService;

    @PostMapping
    public Result<String> add(@RequestBody ScoreAppeal appeal) {
        appeal.setStudentId(UserContext.getUserId());
        appeal.setStatus(0);
        scoreAppealService.save(appeal);
        return Result.success();
    }

    @GetMapping("/my")
    public Result<List<Map<String, Object>>> myAppeals() {
        Integer userId = UserContext.getUserId();
        List<ScoreAppeal> list = scoreAppealService.list(
                new LambdaQueryWrapper<ScoreAppeal>()
                        .eq(ScoreAppeal::getStudentId, userId)
                        .orderByDesc(ScoreAppeal::getCreateTime)
        );
        List<Map<String, Object>> result = new ArrayList<>();
        for (ScoreAppeal a : list) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", a.getId());
            map.put("reason", a.getReason());
            map.put("status", a.getStatus());
            map.put("reply", a.getReply());
            map.put("createTime", a.getCreateTime());
            StudentScore score = studentScoreService.getById(a.getScoreId());
            if (score != null) {
                Course course = courseService.getById(score.getCourseId());
                map.put("courseName", course != null ? course.getCourseName() : "");
                map.put("totalScore", score.getTotalScore());
            }
            result.add(map);
        }
        return Result.success(result);
    }

    @GetMapping("/page")
    public Result<Page<Map<String, Object>>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                                  @RequestParam(defaultValue = "10") Integer pageSize,
                                                  @RequestParam(required = false) Integer status) {
        Page<ScoreAppeal> rawPage = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<ScoreAppeal> wrapper = new LambdaQueryWrapper<>();
        if (status != null) wrapper.eq(ScoreAppeal::getStatus, status);
        wrapper.orderByDesc(ScoreAppeal::getCreateTime);
        scoreAppealService.page(rawPage, wrapper);

        // 批量收集 studentId 和 scoreId
        Set<Integer> studentIds = new HashSet<>();
        Set<Integer> scoreIds = new HashSet<>();
        for (ScoreAppeal a : rawPage.getRecords()) {
            studentIds.add(a.getStudentId());
            scoreIds.add(a.getScoreId());
        }

        Map<Integer, SysUser> userMap = studentIds.isEmpty() ? new HashMap<>() :
                sysUserService.listUsersByIdsIncludeDeleted(new ArrayList<>(studentIds))
                        .stream().collect(Collectors.toMap(SysUser::getId, u -> u));

        Map<Integer, StudentScore> scoreMap = scoreIds.isEmpty() ? new HashMap<>() :
                studentScoreService.listByIds(new ArrayList<>(scoreIds))
                        .stream().collect(Collectors.toMap(StudentScore::getId, s -> s));

        Set<Integer> courseIds = scoreMap.values().stream().map(StudentScore::getCourseId).collect(Collectors.toSet());
        Map<Integer, Course> courseMap = courseIds.isEmpty() ? new HashMap<>() :
                courseService.listByIds(new ArrayList<>(courseIds))
                        .stream().collect(Collectors.toMap(Course::getId, c -> c));

        Page<Map<String, Object>> voPage = new Page<>();
        org.springframework.beans.BeanUtils.copyProperties(rawPage, voPage);
        voPage.setRecords(rawPage.getRecords().stream().map(a -> {
            Map<String, Object> m = new HashMap<>();
            m.put("id", a.getId());
            m.put("studentId", a.getStudentId());
            SysUser u = userMap.get(a.getStudentId());
            m.put("studentName", u != null ? u.getName() : "");
            m.put("scoreId", a.getScoreId());
            StudentScore sc = scoreMap.get(a.getScoreId());
            Course c = sc != null ? courseMap.get(sc.getCourseId()) : null;
            m.put("courseName", c != null ? c.getCourseName() : "");
            m.put("totalScore", sc != null ? sc.getTotalScore() : null);
            m.put("reason", a.getReason());
            m.put("status", a.getStatus());
            m.put("reply", a.getReply());
            m.put("createTime", a.getCreateTime());
            return m;
        }).toList());
        return Result.success(voPage);
    }

    @PutMapping("/handle")
    public Result<String> handle(@RequestParam Integer id,
                                 @RequestParam Integer status,
                                 @RequestParam(required = false) String reply) {
        ScoreAppeal appeal = scoreAppealService.getById(id);
        if (appeal == null) return Result.error("申诉不存在");
        appeal.setStatus(status);
        appeal.setReply(reply);
        scoreAppealService.updateById(appeal);
        return Result.success();
    }
}
