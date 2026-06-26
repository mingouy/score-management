package com.university.score.service;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.entity.Major;
import com.university.score.mapper.MajorMapper;
import com.university.score.service.MajorService;
import org.springframework.stereotype.Service;

@Service
public class MajorServiceImpl extends ServiceImpl<MajorMapper, Major> implements MajorService {
}