package com.university.score.controller;

import com.university.score.common.Result;
import com.university.score.entity.*;
import com.university.score.service.*;
import com.university.score.utils.UserContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/student")
public class StudentController {

    @Autowired
    private StudentInfoService studentInfoService;
    @Autowired
    private SysUserService sysUserService;
    @Autowired
    private ClazzService clazzService;

    @GetMapping("/info")
    public Result<Map<String, Object>> getInfo() {
        Integer userId = UserContext.getUserId();
        if (userId == null) return Result.error(401, "未登录");

        StudentInfo info = studentInfoService.lambdaQuery()
                .eq(StudentInfo::getUserId, userId).one();
        SysUser user = sysUserService.getById(userId);

        Map<String, Object> map = new HashMap<>();
        if (info != null) {
            map.put("studentNo", info.getStudentNo());
            map.put("gender", info.getGender());
            map.put("enrollmentYear", info.getEnrollmentYear());
            map.put("clazzId", info.getClazzId());
            if (info.getClazzId() != null) {
                Clazz clazz = clazzService.getById(info.getClazzId());
                map.put("clazzName", clazz != null ? clazz.getClazzName() : "");
            }
        }
        map.put("name", user != null ? user.getName() : "");
        map.put("username", user != null ? user.getUsername() : "");
        return Result.success(map);
    }

    @PutMapping("/info")
    public Result<String> updateInfo(@RequestBody(required = false) StudentInfo studentInfo) {
        if (studentInfo == null) return Result.error(400, "请求数据为空");
        Integer userId = UserContext.getUserId();
        if (userId == null) return Result.error(401, "未登录");

        studentInfo.setUserId(userId);
        studentInfoService.lambdaUpdate()
                .eq(StudentInfo::getUserId, userId)
                .update(studentInfo);
        if (studentInfo.getName() != null && !studentInfo.getName().isEmpty()) {
            sysUserService.lambdaUpdate()
                    .eq(SysUser::getId, userId)
                    .set(SysUser::getName, studentInfo.getName())
                    .update();
        }
        return Result.success();
    }
}
