package com.university.score.service;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.university.score.entity.ScoreAppeal;
import com.university.score.mapper.ScoreAppealMapper;
import org.springframework.stereotype.Service;

@Service
public class ScoreAppealServiceImpl extends ServiceImpl<ScoreAppealMapper, ScoreAppeal> implements ScoreAppealService {
}
