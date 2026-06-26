package com.university.score.service;

import cn.hutool.crypto.digest.BCrypt;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.dto.LoginDTO;
import com.university.score.entity.*;
import com.university.score.mapper.*;
import com.university.score.service.SysUserService;
import com.university.score.utils.JwtUtil;
import com.university.score.vo.LoginVO;
import com.university.score.vo.SysUserVO;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {

    @Autowired
    private StudentInfoMapper studentInfoMapper;
    @Autowired
    private ClazzMapper clazzMapper;
    @Autowired
    private MajorMapper majorMapper;

    @Override
    public LoginVO login(LoginDTO loginDTO) {
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SysUser::getUsername, loginDTO.getUsername());
        SysUser user = this.getOne(wrapper);

        if (user == null) {
            throw new RuntimeException("账号不存在");
        }
        if (user.getStatus() == 0) {
            throw new RuntimeException("账号已被禁用，请联系管理员");
        }
        if (!BCrypt.checkpw(loginDTO.getPassword(), user.getPassword())) {
            throw new RuntimeException("密码错误");
        }

        String token = JwtUtil.generateToken(user.getId(), user.getRole());
        LoginVO loginVO = new LoginVO();
        loginVO.setToken(token);
        loginVO.setUserId(user.getId());
        loginVO.setUsername(user.getUsername());
        loginVO.setName(user.getName());
        loginVO.setRole(user.getRole());
        return loginVO;
    }

    @Override
    public Page<SysUserVO> getUserPage(Integer pageNum, Integer pageSize, String keyword, Integer role, Integer status) {
        Page<SysUser> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.and(w -> w.like(SysUser::getUsername, keyword)
                    .or().like(SysUser::getName, keyword));
        }
        if (role != null) {
            wrapper.eq(SysUser::getRole, role);
        }
        if (status != null) {
            wrapper.eq(SysUser::getStatus, status);
        }
        wrapper.orderByDesc(SysUser::getId);
        this.page(page, wrapper);
        List<SysUser> records = page.getRecords();

        // 批量查询学生信息
        List<Integer> studentIds = records.stream()
                .filter(u -> u.getRole() == 3).map(SysUser::getId).toList();
        Map<Integer, StudentInfo> studentInfoMap = new HashMap<>();
        Map<Integer, Clazz> clazzMap = new HashMap<>();
        Map<Integer, Major> majorMap = new HashMap<>();
        if (!studentIds.isEmpty()) {
            List<StudentInfo> siList = studentInfoMapper.selectList(
                    new LambdaQueryWrapper<StudentInfo>().in(StudentInfo::getUserId, studentIds));
            for (StudentInfo si : siList) {
                studentInfoMap.put(si.getUserId(), si);
                if (si.getClazzId() != null && !clazzMap.containsKey(si.getClazzId())) {
                    Clazz clazz = clazzMapper.selectById(si.getClazzId());
                    if (clazz != null) {
                        clazzMap.put(si.getClazzId(), clazz);
                        if (clazz.getMajorId() != null && !majorMap.containsKey(clazz.getMajorId())) {
                            Major major = majorMapper.selectById(clazz.getMajorId());
                            if (major != null) majorMap.put(clazz.getMajorId(), major);
                        }
                    }
                }
            }
        }

        Page<SysUserVO> voPage = new Page<>();
        BeanUtils.copyProperties(page, voPage);
        voPage.setRecords(records.stream().map(u -> convertToVO(u, studentInfoMap, clazzMap, majorMap)).toList());
        return voPage;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void addUser(SysUserVO userVO) {
        // 1. 查询是否已有同名的软删除用户（包括已删除的）
        List<SysUser> existUsers = baseMapper.selectByUsernameAll(userVO.getUsername());
        SysUser deletedUser = existUsers.stream().filter(u -> u.getDeleted() == 1).findFirst().orElse(null);

        if (deletedUser != null) {
            // 恢复软删除的用户，保留原 ID 和关联数据
            BeanUtils.copyProperties(userVO, deletedUser);
            deletedUser.setDeleted(0);
            deletedUser.setPassword(BCrypt.hashpw("123456", BCrypt.gensalt()));
            deletedUser.setStatus(1);
            this.updateById(deletedUser);

            if (userVO.getRole() == 3) {
                LambdaQueryWrapper<StudentInfo> siw = new LambdaQueryWrapper<>();
                siw.eq(StudentInfo::getUserId, deletedUser.getId());
                StudentInfo si = studentInfoMapper.selectOne(siw);
                if (si != null) {
                    si.setClazzId(userVO.getClazzId());
                    si.setStudentNo(userVO.getStudentNo());
                    si.setGender(userVO.getGender());
                    si.setEnrollmentYear(userVO.getEnrollmentYear());
                    si.setDeleted(0);
                    studentInfoMapper.updateById(si);
                } else {
                    StudentInfo newSi = new StudentInfo();
                    newSi.setUserId(deletedUser.getId());
                    newSi.setClazzId(userVO.getClazzId());
                    newSi.setStudentNo(userVO.getStudentNo());
                    newSi.setGender(userVO.getGender());
                    newSi.setEnrollmentYear(userVO.getEnrollmentYear());
                    studentInfoMapper.insert(newSi);
                }
            }
            return;
        }

        // 2. 检查活跃账号是否已存在
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SysUser::getUsername, userVO.getUsername());
        if (this.count(wrapper) > 0) {
            throw new RuntimeException("账号已存在");
        }

        // 3. 创建系统用户，默认密码123456
        SysUser user = new SysUser();
        BeanUtils.copyProperties(userVO, user);
        user.setPassword(BCrypt.hashpw("123456", BCrypt.gensalt()));
        user.setStatus(1);
        this.save(user);

        // 4. 如果是学生角色，同步创建学生信息档案
        if (user.getRole() == 3) {
            StudentInfo studentInfo = new StudentInfo();
            studentInfo.setUserId(user.getId());
            studentInfo.setClazzId(userVO.getClazzId());
            studentInfo.setStudentNo(userVO.getStudentNo());
            studentInfo.setGender(userVO.getGender());
            studentInfo.setEnrollmentYear(userVO.getEnrollmentYear());
            studentInfoMapper.insert(studentInfo);
        }
    }

    @Override
    public List<SysUser> listUsersByIdsIncludeDeleted(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) return List.of();
        return baseMapper.selectByIdsRaw(ids);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteUser(Integer id) {
        SysUser user = this.getById(id);
        if (user == null) return;

        // 学生 -> 级联软删除学生信息
        if (user.getRole() == 3) {
            studentInfoMapper.delete(new LambdaQueryWrapper<StudentInfo>()
                    .eq(StudentInfo::getUserId, id));
        }

        // 软删除用户
        this.removeById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateUser(SysUserVO userVO) {
        SysUser user = new SysUser();
        BeanUtils.copyProperties(userVO, user);
        this.updateById(user);

        // 学生角色同步更新学生信息
        if (userVO.getRole() == 3) {
            LambdaQueryWrapper<StudentInfo> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(StudentInfo::getUserId, userVO.getId());
            StudentInfo studentInfo = studentInfoMapper.selectOne(wrapper);
            if (studentInfo != null) {
                studentInfo.setClazzId(userVO.getClazzId());
                studentInfo.setStudentNo(userVO.getStudentNo());
                studentInfo.setGender(userVO.getGender());
                studentInfo.setEnrollmentYear(userVO.getEnrollmentYear());
                studentInfoMapper.updateById(studentInfo);
            }
        }
    }

    @Override
    public SysUserVO getUserDetail(Integer id) {
        SysUser user = this.getById(id);
        return convertToVO(user);
    }

    @Override
    public void resetPassword(Integer id) {
        this.lambdaUpdate()
                .eq(SysUser::getId, id)
                .set(SysUser::getPassword, BCrypt.hashpw("123456", BCrypt.gensalt()))
                .update();
    }

    private SysUserVO convertToVO(SysUser user, Map<Integer, StudentInfo> siMap,
                                   Map<Integer, Clazz> clazzMap, Map<Integer, Major> majorMap) {
        SysUserVO vo = new SysUserVO();
        BeanUtils.copyProperties(user, vo);
        String[] roleNames = {"", "管理员", "教师", "学生"};
        vo.setRoleName(roleNames[user.getRole()]);
        if (user.getRole() == 3) {
            StudentInfo studentInfo = siMap.get(user.getId());
            if (studentInfo != null) {
                vo.setStudentNo(studentInfo.getStudentNo());
                vo.setClazzId(studentInfo.getClazzId());
                vo.setGender(studentInfo.getGender());
                vo.setEnrollmentYear(studentInfo.getEnrollmentYear());
                Clazz clazz = clazzMap.get(studentInfo.getClazzId());
                if (clazz != null) {
                    vo.setClazzName(clazz.getClazzName());
                    vo.setMajorId(clazz.getMajorId());
                    Major major = majorMap.get(clazz.getMajorId());
                    if (major != null) vo.setMajorName(major.getMajorName());
                }
            }
        }
        return vo;
    }

    /**
     * 实体转VO，补充角色名称、班级专业信息（单条查询用）
     */
    private SysUserVO convertToVO(SysUser user) {
        SysUserVO vo = new SysUserVO();
        BeanUtils.copyProperties(user, vo);

        // 角色文本
        String[] roleNames = {"", "管理员", "教师", "学生"};
        vo.setRoleName(roleNames[user.getRole()]);

        // 学生补充班级、专业信息
        if (user.getRole() == 3) {
            LambdaQueryWrapper<StudentInfo> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(StudentInfo::getUserId, user.getId());
            StudentInfo studentInfo = studentInfoMapper.selectOne(wrapper);
            if (studentInfo != null) {
                vo.setStudentNo(studentInfo.getStudentNo());
                vo.setClazzId(studentInfo.getClazzId());
                vo.setGender(studentInfo.getGender());
                vo.setEnrollmentYear(studentInfo.getEnrollmentYear());
                Clazz clazz = clazzMapper.selectById(studentInfo.getClazzId());
                if (clazz != null) {
                    vo.setClazzName(clazz.getClazzName());
                    vo.setMajorId(clazz.getMajorId());
                    // 专业名称
                    Major major = majorMapper.selectById(clazz.getMajorId());
                    if (major != null) {
                        vo.setMajorName(major.getMajorName());
                    }
                }
            }
        }
        return vo;
    }
}