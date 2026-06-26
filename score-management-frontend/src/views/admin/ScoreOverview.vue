<template>
  <el-card>
    <div style="margin-bottom: 16px; display: flex; gap: 12px; flex-wrap: wrap; align-items: center">
      <el-select v-model="filterSemester" placeholder="选择学期" style="width: 200px" clearable @change="search">
        <el-option v-for="s in semesterList" :key="s.id" :label="s.semesterName" :value="s.id" />
      </el-select>
      <el-select v-model="filterCourse" placeholder="选择课程" style="width: 200px" clearable @change="search">
        <el-option v-for="c in courseList" :key="c.id" :label="c.courseName" :value="c.id" />
      </el-select>
      <el-select v-model="filterClazz" placeholder="选择班级" style="width: 200px" clearable @change="search">
        <el-option v-for="c in clazzList" :key="c.id" :label="c.clazzName" :value="c.id" />
      </el-select>
      <el-button type="primary" @click="search">查询</el-button>
      <el-button type="success" @click="exportData" :disabled="tableData.length === 0">导出Excel</el-button>
      <span style="color: #999; font-size: 13px">共 {{ tableData.length }} 条记录</span>
    </div>

    <el-table :data="tableData" border stripe v-loading="loading" max-height="600" style="width: 100%">
      <el-table-column type="index" label="#" width="50" fixed />
      <el-table-column prop="studentNo" label="学号" width="120" />
      <el-table-column prop="studentName" label="学生姓名" width="100" />
      <el-table-column prop="courseName" label="课程" width="140" />
      <el-table-column prop="teacherName" label="授课教师" width="100" />
      <el-table-column prop="semesterName" label="学期" width="180" />
      <el-table-column prop="usualScore" label="平时成绩" width="100" align="center" />
      <el-table-column prop="examScore" label="考试成绩" width="100" align="center" />
      <el-table-column prop="totalScore" label="总评" width="100" align="center">
        <template #default="{ row }">
          <span :style="{ color: row.totalScore < 60 ? '#f56c6c' : row.totalScore >= 90 ? '#67c23a' : '#333', fontWeight: 'bold' }">
            {{ row.totalScore }}
          </span>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'warning'" size="small">
            {{ row.status === 1 ? '已提交' : '暂存' }}
          </el-tag>
        </template>
      </el-table-column>
    </el-table>
  </el-card>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { get } from '../../api/request'
import { getSemesterList } from '../../api/semester'
import { getCourseList } from '../../api/course'
import { getClazzList } from '../../api/clazz'

const semesterList = ref([])
const courseList = ref([])
const clazzList = ref([])
const filterSemester = ref(null)
const filterCourse = ref(null)
const filterClazz = ref(null)
const tableData = ref([])
const loading = ref(false)

onMounted(async () => {
  const [sRes, cRes, clRes] = await Promise.all([
    getSemesterList(), getCourseList(), getClazzList()
  ])
  semesterList.value = sRes.data
  courseList.value = cRes.data
  clazzList.value = clRes.data
  search()
})

async function search() {
  loading.value = true
  const res = await get('/score/allList', {
    semesterId: filterSemester.value,
    courseId: filterCourse.value,
    clazzId: filterClazz.value
  })
  tableData.value = res.data
  loading.value = false
}

function exportData() {
  const rows = [['学号', '学生姓名', '课程', '授课教师', '学期', '平时成绩', '考试成绩', '总评', '状态']]
  tableData.value.forEach(r => {
    rows.push([r.studentNo, r.studentName, r.courseName, r.teacherName, r.semesterName, r.usualScore, r.examScore, r.totalScore, r.status === 1 ? '已提交' : '暂存'])
  })
  let csv = rows.map(r => r.join(',')).join('\n')
  const blob = new Blob(['\uFEFF' + csv], { type: 'text/csv;charset=utf-8;' })
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = '成绩数据_' + new Date().toISOString().slice(0, 10) + '.csv'
  link.click()
  ElMessage.success('导出成功')
}
</script>
