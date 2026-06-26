package com.university.score.vo;

import lombok.Data;

@Data
public class SysUserVO {
    private Integer id;
    private String username;
    private String name;
    private Integer role;
    private String roleName;
    private Integer status;
    // 学生专属信息
    private String studentNo;
    private Integer clazzId;
    private String clazzName;
    private Integer majorId;
    private String majorName;
    private String gender;
    private Integer enrollmentYear;
}