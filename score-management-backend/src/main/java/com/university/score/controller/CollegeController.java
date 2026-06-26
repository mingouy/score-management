package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.College;
import com.university.score.service.CollegeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/college")
public class CollegeController {

    @Autowired
    private CollegeService collegeService;

    /**
     * 分页查询（支持按学院名称模糊搜索）
     */
    @GetMapping("/page")
    public Result<Page<College>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                      @RequestParam(defaultValue = "10") Integer pageSize,
                                      @RequestParam(required = false) String keyword) {
        Page<College> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<College> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.like(College::getCollegeName, keyword);
        }
        wrapper.orderByDesc(College::getId);
        collegeService.page(page, wrapper);
        return Result.success(page);
    }

    /**
     * 查询所有学院（下拉选单用）
     */
    @GetMapping("/list")
    public Result<List<College>> list() {
        return Result.success(collegeService.list());
    }

    /**
     * 新增学院
     */
    @PostMapping
    public Result<String> add(@RequestBody College college) {
        collegeService.save(college);
        return Result.success();
    }

    /**
     * 修改学院a
     */
    @PutMapping
    public Result<String> update(@RequestBody College college) {
        collegeService.updateById(college);
        return Result.success();
    }

    /**
     * 删除学院
     */
    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        collegeService.removeById(id);
        return Result.success();
    }

    /**
     * 根据ID查询详情
     */
    @GetMapping("/{id}")
    public Result<College> getById(@PathVariable Integer id) {
        return Result.success(collegeService.getById(id));
    }
}