package com.university.score.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("semester")
public class Semester {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String semesterName;
    private Integer status;
    @TableLogic
    private Integer deleted;
}