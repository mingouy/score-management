package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.Semester;
import com.university.score.service.SemesterService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/semester")
public class SemesterController {

    @Autowired
    private SemesterService semesterService;

    @GetMapping("/page")
    public Result<Page<Semester>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                       @RequestParam(defaultValue = "10") Integer pageSize,
                                       @RequestParam(required = false) String keyword) {
        Page<Semester> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<Semester> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.like(Semester::getSemesterName, keyword);
        }
        wrapper.orderByDesc(Semester::getId);
        semesterService.page(page, wrapper);
        return Result.success(page);
    }

    @GetMapping("/list")
    public Result<List<Semester>> list() {
        return Result.success(semesterService.list());
    }

    @PostMapping
    public Result<String> add(@RequestBody Semester semester) {
        semesterService.save(semester);
        return Result.success();
    }

    @PutMapping
    public Result<String> update(@RequestBody Semester semester) {
        semesterService.updateById(semester);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        semesterService.removeById(id);
        return Result.success();
    }

    @GetMapping("/{id}")
    public Result<Semester> getById(@PathVariable Integer id) {
        return Result.success(semesterService.getById(id));
    }
}
