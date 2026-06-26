package com.university.score.service;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.entity.TeacherCourse;
import com.university.score.mapper.TeacherCourseMapper;
import org.springframework.stereotype.Service;

@Service
public class TeacherCourseServiceImpl extends ServiceImpl<TeacherCourseMapper, TeacherCourse> implements TeacherCourseService {
}
