package com.university.score.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.entity.Clazz;
import com.university.score.service.ClazzService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/clazz")
public class ClazzController {

    @Autowired
    private ClazzService clazzService;

    @GetMapping("/page")
    public Result<Page<Clazz>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                    @RequestParam(defaultValue = "10") Integer pageSize,
                                    @RequestParam(required = false) String keyword,
                                    @RequestParam(required = false) Integer majorId) {
        Page<Clazz> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<Clazz> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.like(Clazz::getClazzName, keyword);
        }
        if (majorId != null) {
            wrapper.eq(Clazz::getMajorId, majorId);
        }
        wrapper.orderByDesc(Clazz::getId);
        clazzService.page(page, wrapper);
        return Result.success(page);
    }

    @GetMapping("/list")
    public Result<List<Clazz>> list(@RequestParam(required = false) Integer majorId) {
        LambdaQueryWrapper<Clazz> wrapper = new LambdaQueryWrapper<>();
        if (majorId != null) {
            wrapper.eq(Clazz::getMajorId, majorId);
        }
        return Result.success(clazzService.list(wrapper));
    }

    @PostMapping
    public Result<String> add(@RequestBody Clazz clazz) {
        clazzService.save(clazz);
        return Result.success();
    }

    @PutMapping
    public Result<String> update(@RequestBody Clazz clazz) {
        clazzService.updateById(clazz);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        clazzService.removeById(id);
        return Result.success();
    }

    @GetMapping("/{id}")
    public Result<Clazz> getById(@PathVariable Integer id) {
        return Result.success(clazzService.getById(id));
    }
}
