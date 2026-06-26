package com.university.score.controller;

import com.university.score.common.Result;
import com.university.score.service.DataInitService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/data")
public class DataInitController {

    @Autowired
    private DataInitService dataInitService;

    @PostMapping("/init")
    public Result<Map<String, Object>> initData() {
        Map<String, Object> result = dataInitService.enrichData();
        int filled = dataInitService.fillMissingScores();
        result.put("filled", filled);
        return Result.success(result);
    }
}
