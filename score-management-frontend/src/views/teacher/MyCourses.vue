<template>
  <el-card>
    <div style="margin-bottom: 16px; display: flex; gap: 12px">
      <el-select v-model="semesterFilter" placeholder="选择学期" style="width: 240px" clearable @change="fetchData">
        <el-option v-for="s in semesterList" :key="s.id" :label="s.semesterName" :value="s.id" />
      </el-select>
    </div>
    <el-table :data="courseList" border stripe v-loading="loading">
      <el-table-column prop="courseNo" label="课程编号" width="120" />
      <el-table-column prop="courseName" label="课程名称" />
      <el-table-column prop="credit" label="学分" width="80" />
      <el-table-column prop="clazzName" label="授课班级" />
      <el-table-column prop="semesterName" label="学期" />
      <el-table-column prop="studentCount" label="学生人数" width="100" />
      <el-table-column label="操作" width="200">
        <template #default="{ row }">
          <el-button size="small" type="primary" @click="$router.push({ path: '/teacher/scoreEntry', query: { courseId: row.courseId, clazzId: row.clazzId, semesterId: row.semesterId, courseName: row.courseName, clazzName: row.clazzName } })">成绩录入</el-button>
          <el-button size="small" @click="$router.push({ path: '/teacher/statistics', query: { courseId: row.courseId, clazzId: row.clazzId, semesterId: row.semesterId, courseName: row.courseName, clazzName: row.clazzName } })">统计</el-button>
        </template>
      </el-table-column>
    </el-table>
  </el-card>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getMyCourses } from '../../api/teacher'
import { getSemesterList } from '../../api/semester'
import { useUserStore } from '../../store/user'

const store = useUserStore()
const semesterList = ref([])
const semesterFilter = ref(null)
const courseList = ref([])
const loading = ref(false)

onMounted(async () => {
  const res = await getSemesterList()
  semesterList.value = res.data
  fetchData()
})

async function fetchData() {
  loading.value = true
  const res = await getMyCourses({ semesterId: semesterFilter.value })
  courseList.value = res.data
  loading.value = false
}
</script>
