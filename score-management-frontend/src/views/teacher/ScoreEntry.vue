<template>
  <el-card>
    <div style="margin-bottom: 16px">
      <h3>{{ courseName }} - {{ clazzName }}</h3>
      <el-tag type="success" v-if="submitted">成绩已提交</el-tag>
      <el-tag type="warning" v-else>暂存状态</el-tag>
    </div>
    <el-table :data="studentList" border stripe v-loading="loading">
      <el-table-column prop="studentNo" label="学号" width="120" />
      <el-table-column prop="name" label="姓名" width="100" />
      <el-table-column prop="gender" label="性别" width="60" />
      <el-table-column label="平时成绩" width="150">
        <template #default="{ row }">
          <el-input-number v-model="row.usualScore" :min="0" :max="100" :step="0.5" :disabled="submitted || row.scoreStatus === 1" size="small" />
        </template>
      </el-table-column>
      <el-table-column label="考试成绩" width="150">
        <template #default="{ row }">
          <el-input-number v-model="row.examScore" :min="0" :max="100" :step="0.5" :disabled="submitted || row.scoreStatus === 1" size="small" />
        </template>
      </el-table-column>
      <el-table-column label="总评" width="100">
        <template #default="{ row }">
          {{ row.usualScore != null && row.examScore != null ? (row.usualScore * 0.3 + row.examScore * 0.7).toFixed(1) : '-' }}
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.scoreStatus === 1 ? 'success' : 'info'" size="small">
            {{ row.scoreStatus === 1 ? '已提交' : '未录入' }}
          </el-tag>
        </template>
      </el-table-column>
    </el-table>
    <div style="margin-top: 16px; display: flex; gap: 12px">
      <el-button type="primary" @click="batchSave" :disabled="submitted || saving" :loading="saving">暂存成绩</el-button>
      <el-popconfirm title="确定提交？提交后无法修改" @confirm="handleSubmit">
        <template #reference>
          <el-button type="success" :disabled="submitted || submitting" :loading="submitting">正式提交</el-button>
        </template>
      </el-popconfirm>
      <el-button v-if="submitted" type="info" @click="goStatistics">查看统计</el-button>
    </div>
  </el-card>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getStudents } from '../../api/teacher'
import { batchSaveScore, submitScore } from '../../api/score'
import { useUserStore } from '../../store/user'

const route = useRoute()
const router = useRouter()
const store = useUserStore()
const courseName = ref(route.query.courseName || '')
const clazzName = ref(route.query.clazzName || '')
const courseId = ref(parseInt(route.query.courseId) || 0)
const clazzId = ref(parseInt(route.query.clazzId) || 0)
const semesterId = ref(parseInt(route.query.semesterId) || 0)
const studentList = ref([])
const loading = ref(false)
const saving = ref(false)
const submitting = ref(false)
const submitted = ref(false)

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
  loading.value = true
  const res = await getStudents({ courseId: courseId.value, clazzId: clazzId.value, semesterId: semesterId.value })
  studentList.value = res.data
  submitted.value = res.data.every(s => s.scoreStatus === 1) && res.data.length > 0
  loading.value = false
})

async function batchSave() {
  saving.value = true
  const scores = studentList.value.map(s => ({
    id: s.scoreId, studentId: s.studentId, courseId: courseId.value,
    semesterId: semesterId.value, teacherId: store.userInfo.userId,
    usualScore: s.usualScore, examScore: s.examScore
  }))
  try {
    await batchSaveScore(scores)
    ElMessage.success('暂存成功')
  } catch (e) {}
  saving.value = false
}

async function handleSubmit() {
  submitting.value = true
  try {
    await batchSave()
    await submitScore({
      teacherId: store.userInfo.userId, courseId: courseId.value,
      clazzId: clazzId.value, semesterId: semesterId.value
    })
    ElMessage.success('成绩已提交，已锁定')
    submitted.value = true
    const ctx = { courseId: courseId.value, clazzId: clazzId.value, semesterId: semesterId.value, courseName: courseName.value, clazzName: clazzName.value }
    sessionStorage.setItem('scoreContext', JSON.stringify(ctx))
  } catch (e) {}
  submitting.value = false
}

function goStatistics() {
  const ctx = { courseId: courseId.value, clazzId: clazzId.value, semesterId: semesterId.value, courseName: courseName.value, clazzName: clazzName.value }
  router.push({ path: '/teacher/statistics', query: ctx })
}
</script>
