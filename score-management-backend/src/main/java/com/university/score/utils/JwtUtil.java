package com.university.score.utils;

import cn.hutool.jwt.JWT;
import cn.hutool.jwt.JWTUtil;
import cn.hutool.jwt.signers.JWTSigner;
import cn.hutool.jwt.signers.JWTSignerUtil;

public class JwtUtil {
    // 密钥，作业场景可固定，生产环境需配置化
    private static final byte[] KEY = "university_score_management_secret_key".getBytes();
    private static final JWTSigner SIGNER = JWTSignerUtil.hs256(KEY);
    // 令牌有效期：7天
    private static final long EXPIRE_TIME = 7 * 24 * 60 * 60 * 1000L;

    /**
     * 生成token
     */
    public static String generateToken(Integer userId, Integer role) {
        return JWT.create()
                .setPayload("userId", userId)
                .setPayload("role", role)
                .setExpiresAt(new java.util.Date(System.currentTimeMillis() + EXPIRE_TIME))
                .setSigner(SIGNER)
                .sign();
    }

    /**
     * 校验token并解析
     */
    public static JWT parseToken(String token) {
        try {
            if (token != null && token.startsWith("Bearer ")) {
                token = token.substring(7);
            }
            if (JWTUtil.verify(token, KEY)) {
                return JWTUtil.parseToken(token);
            }
            return null;
        } catch (Exception e) {
            return null;
        }
    }
}