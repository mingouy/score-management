package com.university.score.vo;

import lombok.Data;

@Data
public class LoginVO {
    private String token; // 登录令牌
    private Integer userId;
    private String username;
    private String name;
    private Integer role; // 用户角色
}