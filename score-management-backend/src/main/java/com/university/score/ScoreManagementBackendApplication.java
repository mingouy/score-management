package com.university.score;

import cn.hutool.crypto.digest.BCrypt;
import com.university.score.entity.SysUser;
import com.university.score.mapper.SysUserMapper;
import com.university.score.service.DataInitService;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

import java.util.Map;

@SpringBootApplication
@MapperScan("com.university.score.mapper")
public class ScoreManagementBackendApplication {
    public static void main(String[] args) {
        SpringApplication.run(ScoreManagementBackendApplication.class, args);
    }

    @Bean
    CommandLineRunner initSystem(SysUserMapper sysUserMapper, DataInitService dataInitService) {
        return args -> {
            // 1. 修复所有用户密码为123456
            int fixed = 0;
            for (SysUser user : sysUserMapper.selectList(null)) {
                if (!BCrypt.checkpw("123456", user.getPassword())) {
                    user.setPassword(BCrypt.hashpw("123456", BCrypt.gensalt()));
                    sysUserMapper.updateById(user);
                    fixed++;
                }
            }
            if (fixed > 0) {
                System.out.println("✅ 已修复 " + fixed + " 个用户的密码为123456");
            }

            // 2. 自动补充测试数据（每班每学期至少5门课）
            try {
                Map<String, Object> result = dataInitService.enrichData();
                int tcAdded = ((Number) result.getOrDefault("tcAdded", 0)).intValue();
                int scoreAdded = ((Number) result.getOrDefault("scoreAdded", 0)).intValue();
                if (tcAdded > 0 || scoreAdded > 0) {
                    System.out.println("✅ 数据自动扩充完成：新增授课 " + tcAdded + " 条，成绩 " + scoreAdded + " 条");
                } else {
                    System.out.println("ℹ️ 数据已充足，无需扩充");
                }
            } catch (Exception e) {
                System.out.println("⚠️ 数据扩充异常（可忽略）: " + e.getMessage());
            }

            // 3. 补全已有学生缺漏的成绩
            try {
                int filled = dataInitService.fillMissingScores();
                if (filled > 0) {
                    System.out.println("✅ 补全学生缺漏成绩 " + filled + " 条");
                }
            } catch (Exception e) {
                System.out.println("⚠️ 补全成绩异常（可忽略）: " + e.getMessage());
            }
        };
    }
}
