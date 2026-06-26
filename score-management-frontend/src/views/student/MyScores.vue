<template>
  <div>
    <el-row :gutter="20" style="margin-bottom: 16px">
      <el-col :span="6">
        <el-card shadow="hover" style="text-align: center">
          <div class="stat-box">
            <div class="stat-num">{{ gpaData.gpa }}</div>
            <div class="stat-lbl">平均绩点 (GPA)</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" style="text-align: center">
          <div class="stat-box">
            <div class="stat-num">{{ gpaData.totalCredits }}</div>
            <div class="stat-lbl">总学分</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" style="text-align: center">
          <div class="stat-box">
            <div class="stat-num">{{ gpaData.courseCount }}</div>
            <div class="stat-lbl">课程数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" style="text-align: center">
          <div class="stat-box">
            <div class="stat-num" style="color: #1890ff">{{ rankingData.classRank }}/{{ rankingData.classTotal }}</div>
            <div class="stat-lbl">班级排名</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-card>
      <template #header>
        <div style="display: flex; align-items: center; justify-content: space-between">
          <span>成绩明细</span>
          <el-select v-model="semesterFilter" placeholder="全部学期" style="width: 240px" clearable @change="fetchData">
            <el-option v-for="s in semesterList" :key="s.id" :label="s.semesterName" :value="s.id" />
          </el-select>
        </div>
      </template>
      <el-table :data="scoreList" border stripe v-loading="loading" style="width: 100%">
        <el-table-column type="index" label="#" width="50" />
        <el-table-column prop="semesterName" label="学期" width="180" />
        <el-table-column prop="courseName" label="课程名称" min-width="140" />
        <el-table-column prop="courseNo" label="课程编号" width="110" />
        <el-table-column prop="credit" label="学分" width="70" align="center" />
        <el-table-column prop="teacherName" label="授课教师" width="100" />
        <el-table-column prop="usualScore" label="平时成绩" width="100" align="center" />
        <el-table-column prop="examScore" label="考试成绩" width="100" align="center" />
        <el-table-column prop="totalScore" label="总评" width="100" align="center" fixed="right">
          <template #default="{ row }">
            <el-tag :type="row.totalScore >= 60 ? (row.totalScore >= 90 ? 'success' : 'primary') : 'danger'" size="large" effect="dark">
              {{ row.totalScore }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getMyScores, getGpa, getRanking } from '../../api/score'
import { getSemesterList } from '../../api/semester'

const loading = ref(false)
const semesterList = ref([])
const semesterFilter = ref(null)
const scoreList = ref([])
const gpaData = ref({ gpa: 0, totalCredits: 0, courseCount: 0 })
const rankingData = ref({ classRank: 0, classTotal: 0, majorRank: 0, majorTotal: 0 })

onMounted(async () => {
  const sRes = await getSemesterList()
  semesterList.value = sRes.data
  fetchData()
  fetchStats()
})

async function fetchData() {
  loading.value = true
  const res = await getMyScores({ semesterId: semesterFilter.value })
  scoreList.value = res.data
  loading.value = false
}

async function fetchStats() {
  const [gpaRes, rankRes] = await Promise.all([
    getGpa({ semesterId: semesterFilter.value }),
    getRanking({ semesterId: semesterFilter.value })
  ])
  gpaData.value = gpaRes.data
  rankingData.value = rankRes.data
}
</script>

<style scoped>
.stat-box { padding: 10px 0; }
.stat-num { font-size: 28px; font-weight: bold; color: #333; }
.stat-lbl { font-size: 13px; color: #999; margin-top: 4px; }
</style>
