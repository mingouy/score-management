package com.university.score.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.university.score.entity.SysUser;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface SysUserMapper extends BaseMapper<SysUser> {
    @Select("<script>SELECT id, username, name, password, role, status, deleted, create_time, update_time FROM sys_user WHERE id IN <foreach collection='ids' item='id' open='(' separator=',' close=')'>#{id}</foreach></script>")
    List<SysUser> selectByIdsRaw(@Param("ids") List<Integer> ids);

    @Select("SELECT id, username, name, password, role, status, deleted, create_time, update_time FROM sys_user WHERE username = #{username}")
    List<SysUser> selectByUsernameAll(@Param("username") String username);
}