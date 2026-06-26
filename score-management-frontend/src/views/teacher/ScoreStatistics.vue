<template>
  <el-card>
    <div style="margin-bottom: 16px">
      <h3>{{ courseName }} - {{ clazzName }} 成绩统计</h3>
    </div>
    <el-row :gutter="20" style="margin-bottom: 20px">
      <el-col :span="6">
        <el-statistic title="总人数" :value="stats.totalCount" />
      </el-col>
      <el-col :span="6">
        <el-statistic title="平均分" :value="stats.avgScore" />
      </el-col>
      <el-col :span="6">
        <el-statistic title="及格人数" :value="stats.passCount" />
      </el-col>
      <el-col :span="6">
        <el-statistic title="及格率" :value="stats.passRate" suffix="%" />
      </el-col>
    </el-row>

    <h4 style="margin-bottom: 12px">分数段分布</h4>
    <el-table :data="distributionData" border>
      <el-table-column prop="range" label="分数段" />
      <el-table-column prop="count" label="人数" />
      <el-table-column label="占比">
        <template #default="{ row }">
          {{ stats.totalCount ? (row.count / stats.totalCount * 100).toFixed(1) : 0 }}%
        </template>
      </el-table-column>
    </el-table>
  </el-card>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getScoreStatistics } from '../../api/score'
import { useUserStore } from '../../store/user'

const route = useRoute()
const router = useRouter()
const store = useUserStore()
const courseName = ref(route.query.courseName || '')
const clazzName = ref(route.query.clazzName || '')
const courseId = ref(parseInt(route.query.courseId) || 0)
const clazzId = ref(parseInt(route.query.clazzId) || 0)
const semesterId = ref(parseInt(route.query.semesterId) || 0)
const stats = ref({ totalCount: 0, avgScore: 0, passCount: 0, failCount: 0, passRate: 0, distribution: {} })

const distributionData = computed(() => {
  const d = stats.value.distribution || {}
  return Object.entries(d).map(([range, count]) => ({ range, count }))
})

onMounted(async () => {
  if (!courseId.value || !clazzId.value || !semesterId.value) {
    const saved = sessionStorage.getItem('scoreContext')
    if (saved) {
      const ctx = JSON.parse(saved)
      courseId.value = ctx.courseId; clazzId.value = ctx.clazzId
      semesterId.value = ctx.semesterId
      courseName.value = ctx.courseName || ''; clazzName.value = ctx.clazzName || ''
    }
  }
  if (!courseId.value || !clazzId.value || !semesterId.value) {
    ElMessage.warning('缺少课程/班级/学期参数，请从课程列表进入')
    return router.push('/teacher/courses')
  }
  sessionStorage.setItem('scoreContext', JSON.stringify({ courseId: courseId.value, clazzId: clazzId.value, semesterId: semesterId.value, courseName: courseName.value, clazzName: clazzName.value }))
  const res = await getScoreStatistics({
    teacherId: store.userInfo.userId, courseId: courseId.value,
    clazzId: clazzId.value, semesterId: semesterId.value
  })
  stats.value = res.data
})
</script>
