package com.university.score.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.university.score.entity.Course;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface CourseMapper extends BaseMapper<Course> {
}
