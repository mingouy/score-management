package com.university.score.controller;

import com.university.score.common.Result;
import com.university.score.dto.LoginDTO;
import com.university.score.service.SysUserService;
import com.university.score.vo.LoginVO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
public class AuthController {

    @Autowired
    private SysUserService sysUserService;

    @PostMapping("/login")
    public Result<LoginVO> login(@RequestBody(required = false) LoginDTO loginDTO) {
        if (loginDTO == null || loginDTO.getUsername() == null || loginDTO.getPassword() == null) {
            return Result.error(400, "请输入账号和密码");
        }
        LoginVO loginVO = sysUserService.login(loginDTO);
        return Result.success(loginVO);
    }
}