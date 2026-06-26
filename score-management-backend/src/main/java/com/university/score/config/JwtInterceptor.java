package com.university.score.config;

import cn.hutool.jwt.JWT;
import com.university.score.utils.JwtUtil;
import com.university.score.utils.UserContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

@Component
public class JwtInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if ("OPTIONS".equals(request.getMethod())) return true;

        String auth = request.getHeader("Authorization");
        if (auth == null || !auth.startsWith("Bearer ")) {
            write401(response);
            return false;
        }

        String token = auth.substring(7);
        JWT jwt = JwtUtil.parseToken(token);
        if (jwt == null) {
            write401(response);
            return false;
        }

        cn.hutool.json.JSONObject payload;
        try {
            payload = jwt.getPayload().getClaimsJson();
        } catch (Exception e) {
            write401(response);
            return false;
        }

        Integer userId = payload.get("userId", Integer.class);
        Integer role = payload.get("role", Integer.class);
        if (userId == null || role == null) {
            write401(response);
            return false;
        }
        UserContext.setUserId(userId);
        UserContext.setRole(role);
        return true;
    }

    private void write401(HttpServletResponse response) throws Exception {
        response.setStatus(401);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"code\":401,\"message\":\"登录已过期，请重新登录\"}");
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) {
        // 请求结束清空上下文，避免内存泄漏
        UserContext.clear();
    }
}