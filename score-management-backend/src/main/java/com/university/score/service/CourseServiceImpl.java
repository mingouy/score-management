package com.university.score.service;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.entity.Course;
import com.university.score.mapper.CourseMapper;
import org.springframework.stereotype.Service;

@Service
public class CourseServiceImpl extends ServiceImpl<CourseMapper, Course> implements CourseService {
}
