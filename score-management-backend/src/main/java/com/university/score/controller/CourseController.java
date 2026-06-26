package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.Course;
import com.university.score.service.CourseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/course")
public class CourseController {

    @Autowired
    private CourseService courseService;

    @GetMapping("/page")
    public Result<Page<Course>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                     @RequestParam(defaultValue = "10") Integer pageSize,
                                     @RequestParam(required = false) String keyword,
                                     @RequestParam(required = false) Integer majorId) {
        Page<Course> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<Course> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.like(Course::getCourseName, keyword).or().like(Course::getCourseNo, keyword);
        }
        if (majorId != null) {
            wrapper.eq(Course::getMajorId, majorId);
        }
        wrapper.orderByDesc(Course::getId);
        courseService.page(page, wrapper);
        return Result.success(page);
    }

    @GetMapping("/list")
    public Result<List<Course>> list(@RequestParam(required = false) Integer majorId) {
        LambdaQueryWrapper<Course> wrapper = new LambdaQueryWrapper<>();
        if (majorId != null) {
            wrapper.eq(Course::getMajorId, majorId);
        }
        return Result.success(courseService.list(wrapper));
    }

    @PostMapping
    public Result<String> add(@RequestBody Course course) {
        courseService.save(course);
        return Result.success();
    }

    @PutMapping
    public Result<String> update(@RequestBody Course course) {
        courseService.updateById(course);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        courseService.removeById(id);
        return Result.success();
    }

    @GetMapping("/{id}")
    public Result<Course> getById(@PathVariable Integer id) {
        return Result.success(courseService.getById(id));
    }
}
