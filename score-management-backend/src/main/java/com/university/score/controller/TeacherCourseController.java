package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.TeacherCourse;
import com.university.score.service.TeacherCourseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/teacherCourse")
public class TeacherCourseController {

    @Autowired
    private TeacherCourseService teacherCourseService;

    @GetMapping("/page")
    public Result<Page<TeacherCourse>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                            @RequestParam(defaultValue = "10") Integer pageSize,
                                            @RequestParam(required = false) Integer teacherId,
                                            @RequestParam(required = false) Integer courseId,
                                            @RequestParam(required = false) Integer semesterId) {
        Page<TeacherCourse> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<TeacherCourse> wrapper = new LambdaQueryWrapper<>();
        if (teacherId != null) wrapper.eq(TeacherCourse::getTeacherId, teacherId);
        if (courseId != null) wrapper.eq(TeacherCourse::getCourseId, courseId);
        if (semesterId != null) wrapper.eq(TeacherCourse::getSemesterId, semesterId);
        wrapper.orderByDesc(TeacherCourse::getId);
        teacherCourseService.page(page, wrapper);
        return Result.success(page);
    }

    @GetMapping("/list")
    public Result<List<TeacherCourse>> list(@RequestParam(required = false) Integer teacherId,
                                            @RequestParam(required = false) Integer semesterId) {
        LambdaQueryWrapper<TeacherCourse> wrapper = new LambdaQueryWrapper<>();
        if (teacherId != null) wrapper.eq(TeacherCourse::getTeacherId, teacherId);
        if (semesterId != null) wrapper.eq(TeacherCourse::getSemesterId, semesterId);
        return Result.success(teacherCourseService.list(wrapper));
    }

    @PostMapping
    public Result<String> add(@RequestBody TeacherCourse teacherCourse) {
        teacherCourseService.save(teacherCourse);
        return Result.success();
    }

    @PutMapping
    public Result<String> update(@RequestBody TeacherCourse teacherCourse) {
        teacherCourseService.updateById(teacherCourse);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        teacherCourseService.removeById(id);
        return Result.success();
    }

    @GetMapping("/{id}")
    public Result<TeacherCourse> getById(@PathVariable Integer id) {
        return Result.success(teacherCourseService.getById(id));
    }
}
