package com.university.score.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.university.score.dto.LoginDTO;
import com.university.score.entity.SysUser;
import com.university.score.vo.LoginVO;
import com.university.score.vo.SysUserVO;

import java.util.List;

public interface SysUserService extends IService<SysUser> {
    LoginVO login(LoginDTO loginDTO);

    Page<SysUserVO> getUserPage(Integer pageNum, Integer pageSize, String keyword, Integer role, Integer status);

    void addUser(SysUserVO userVO);

    void updateUser(SysUserVO userVO);

    SysUserVO getUserDetail(Integer id);

    void resetPassword(Integer id);

    List<SysUser> listUsersByIdsIncludeDeleted(List<Integer> ids);

    void deleteUser(Integer id);
}