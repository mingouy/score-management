package com.university.score.service;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.entity.Clazz;
import com.university.score.mapper.ClazzMapper;
import com.university.score.service.ClazzService;
import org.springframework.stereotype.Service;

@Service
public class ClazzServiceImpl extends ServiceImpl<ClazzMapper, Clazz> implements ClazzService {
}