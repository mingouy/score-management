package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.Major;
import com.university.score.service.MajorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/major")
public class MajorController {

    @Autowired
    private MajorService majorService;

    /**
     * 分页查询（支持专业名模糊搜索、学院ID筛选）
     */
    @GetMapping("/page")
    public Result<Page<Major>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                    @RequestParam(defaultValue = "10") Integer pageSize,
                                    @RequestParam(required = false) String keyword,
                                    @RequestParam(required = false) Integer collegeId) {
        Page<Major> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<Major> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.like(Major::getMajorName, keyword);
        }
        if (collegeId != null) {
            wrapper.eq(Major::getCollegeId, collegeId);
        }
        wrapper.orderByDesc(Major::getId);
        majorService.page(page, wrapper);
        return Result.success(page);
    }

    /**
     * 查询所有专业（下拉选单用）
     */
    @GetMapping("/list")
    public Result<List<Major>> list(@RequestParam(required = false) Integer collegeId) {
        LambdaQueryWrapper<Major> wrapper = new LambdaQueryWrapper<>();
        if (collegeId != null) {
            wrapper.eq(Major::getCollegeId, collegeId);
        }
        return Result.success(majorService.list(wrapper));
    }

    /**
     * 新增专业
     */
    @PostMapping
    public Result<String> add(@RequestBody Major major) {
        majorService.save(major);
        return Result.success();
    }

    /**
     * 修改专业
     */
    @PutMapping
    public Result<String> update(@RequestBody Major major) {
        majorService.updateById(major);
        return Result.success();
    }

    /**
     * 删除专业
     */
    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        majorService.removeById(id);
        return Result.success();
    }

    /**
     * 根据ID查询详情
     */
    @GetMapping("/{id}")
    public Result<Major> getById(@PathVariable Integer id) {
        return Result.success(majorService.getById(id));
    }
}