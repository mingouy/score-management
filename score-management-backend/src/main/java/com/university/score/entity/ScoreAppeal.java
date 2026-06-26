package com.university.score.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("score_appeal")
public class ScoreAppeal {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer studentId;
    private Integer scoreId;
    private String reason;
    private Integer status;
    private String reply;
    private LocalDateTime createTime;
}
