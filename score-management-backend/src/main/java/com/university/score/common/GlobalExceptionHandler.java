package com.university.score.common;

import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public Result<String> handleException(Exception e) {
        log.error("系统异常", e);
        String msg = e.getMessage();
        if (msg != null && msg.contains("Duplicate entry")) {
            return Result.error(400, "数据重复，请检查唯一性约束");
        }
        if (msg != null && msg.contains("foreign key")) {
            return Result.error(400, "该数据已被其他记录引用，无法删除");
        }
        return Result.error(500, "服务器内部错误，请联系管理员");
    }

    @ExceptionHandler(RuntimeException.class)
    public Result<String> handleRuntime(RuntimeException e) {
        log.warn("业务异常: {}", e.getMessage());
        return Result.error(400, e.getMessage());
    }
}