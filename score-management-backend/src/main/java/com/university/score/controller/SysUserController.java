package com.university.score.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.university.score.common.Result;
import com.university.score.service.SysUserService;
import com.university.score.vo.SysUserVO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/admin/user")
public class SysUserController {

    @Autowired
    private SysUserService sysUserService;

    /**
     * 分页查询用户列表
     * @param keyword 账号/姓名模糊搜索
     * @param role 角色筛选
     * @param status 状态筛选
     */
    @GetMapping("/page")
    public Result<Page<SysUserVO>> page(@RequestParam(defaultValue = "1") Integer pageNum,
                                        @RequestParam(defaultValue = "10") Integer pageSize,
                                        @RequestParam(required = false) String keyword,
                                        @RequestParam(required = false) Integer role,
                                        @RequestParam(required = false) Integer status) {
        Page<SysUserVO> page = sysUserService.getUserPage(pageNum, pageSize, keyword, role, status);
        return Result.success(page);
    }

    /**
     * 新增用户
     */
    @PostMapping
    public Result<String> add(@RequestBody SysUserVO userVO) {
        sysUserService.addUser(userVO);
        return Result.success();
    }

    /**
     * 修改用户
     */
    @PutMapping
    public Result<String> update(@RequestBody SysUserVO userVO) {
        sysUserService.updateUser(userVO);
        return Result.success();
    }

    /**
     * 删除用户（级联逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<String> delete(@PathVariable Integer id) {
        sysUserService.deleteUser(id);
        return Result.success();
    }

    /**
     * 切换账号状态（启用/禁用）
     */
    @PutMapping("/status/{id}")
    public Result<String> switchStatus(@PathVariable Integer id, @RequestParam Integer status) {
        sysUserService.lambdaUpdate()
                .eq(com.university.score.entity.SysUser::getId, id)
                .set(com.university.score.entity.SysUser::getStatus, status)
                .update();
        return Result.success();
    }

    /**
     * 查询用户详情
     */
    @GetMapping("/{id}")
    public Result<SysUserVO> getDetail(@PathVariable Integer id) {
        return Result.success(sysUserService.getUserDetail(id));
    }

    /**
     * 重置用户密码为123456
     */
    @PutMapping("/resetPassword/{id}")
    public Result<String> resetPassword(@PathVariable Integer id) {
        sysUserService.resetPassword(id);
        return Result.success();
    }
}