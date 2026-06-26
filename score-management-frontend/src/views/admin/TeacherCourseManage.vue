<template>
  <div>
    <el-card>
      <div style="margin-bottom: 16px; display: flex; gap: 12px">
        <el-select v-model="filterTeacher" placeholder="选择教师" style="width: 200px" clearable @change="search">
          <el-option v-for="t in teacherList" :key="t.id" :label="t.name" :value="t.id" />
        </el-select>
        <el-select v-model="filterSemester" placeholder="选择学期" style="width: 200px" clearable @change="search">
          <el-option v-for="s in semesterList" :key="s.id" :label="s.semesterName" :value="s.id" />
        </el-select>
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button type="success" @click="showDialog()">新增授课</el-button>
      </div>
      <el-table :data="tableData" border stripe v-loading="loading">
        <el-table-column type="index" label="#" width="50" />
        <el-table-column label="教师">
          <template #default="{ row }">{{ getTeacherName(row.teacherId) }}</template>
        </el-table-column>
        <el-table-column label="课程">
          <template #default="{ row }">{{ getCourseName(row.courseId) }}</template>
        </el-table-column>
        <el-table-column label="班级">
          <template #default="{ row }">{{ getClazzName(row.clazzId) }}</template>
        </el-table-column>
        <el-table-column label="学期">
          <template #default="{ row }">{{ getSemesterName(row.semesterId) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="120">
          <template #default="{ row }">
            <el-popconfirm title="确定删除?" @confirm="handleDelete(row.id)">
              <template #reference>
                <el-button size="small" type="danger">删除</el-button>
              </template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
        v-model:current-page="pageNum" v-model:page-size="pageSize" :total="total"
        layout="total, prev, pager, next" style="margin-top: 16px; justify-content: flex-end" @current-change="fetchData"
      />
    </el-card>

    <el-dialog v-model="dialogVisible" title="新增授课关联" width="450px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="教师" prop="teacherId">
          <el-select v-model="form.teacherId" style="width: 100%">
            <el-option v-for="t in teacherList" :key="t.id" :label="t.name" :value="t.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="课程" prop="courseId">
          <el-select v-model="form.courseId" style="width: 100%">
            <el-option v-for="c in courseList" :key="c.id" :label="c.courseName" :value="c.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="班级" prop="clazzId">
          <el-select v-model="form.clazzId" style="width: 100%">
            <el-option v-for="c in clazzList" :key="c.id" :label="c.clazzName" :value="c.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="学期" prop="semesterId">
          <el-select v-model="form.semesterId" style="width: 100%">
            <el-option v-for="s in semesterList" :key="s.id" :label="s.semesterName" :value="s.id" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSave">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getTeacherCoursePage, addTeacherCourse, deleteTeacherCourse } from '../../api/teacherCourse'
import { getCourseList } from '../../api/course'
import { getSemesterList } from '../../api/semester'
import { getClazzList } from '../../api/clazz'
import { getUserPage } from '../../api/user'

const teacherList = ref([])
const courseList = ref([])
const semesterList = ref([])
const clazzList = ref([])
const filterTeacher = ref(null)
const filterSemester = ref(null)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const formRef = ref(null)
const form = reactive({ teacherId: null, courseId: null, clazzId: null, semesterId: null })
const rules = {
  teacherId: [{ required: true, message: '请选择教师', trigger: 'change' }],
  courseId: [{ required: true, message: '请选择课程', trigger: 'change' }],
  clazzId: [{ required: true, message: '请选择班级', trigger: 'change' }],
  semesterId: [{ required: true, message: '请选择学期', trigger: 'change' }]
}

onMounted(async () => {
  const [tRes, cRes, sRes, clRes] = await Promise.all([
    getUserPage({ pageSize: 200, role: 2 }),
    getCourseList(),
    getSemesterList(),
    getClazzList()
  ])
  teacherList.value = tRes.data.records || []
  courseList.value = cRes.data
  semesterList.value = sRes.data
  clazzList.value = clRes.data
  fetchData()
})

async function fetchData() {
  loading.value = true
  const res = await getTeacherCoursePage({ pageNum: pageNum.value, pageSize: pageSize.value, teacherId: filterTeacher.value, semesterId: filterSemester.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function showDialog() {
  form.teacherId = null; form.courseId = null; form.clazzId = null; form.semesterId = null
  dialogVisible.value = true
}

function getTeacherName(id) { const t = teacherList.value.find(x => x.id === id); return t ? t.name : id }
function getCourseName(id) { const c = courseList.value.find(x => x.id === id); return c ? c.courseName : id }
function getClazzName(id) { const c = clazzList.value.find(x => x.id === id); return c ? c.clazzName : id }
function getSemesterName(id) { const s = semesterList.value.find(x => x.id === id); return s ? s.semesterName : id }

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  try {
    await addTeacherCourse(form)
    ElMessage.success('操作成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}

async function handleDelete(id) {
  try {
    await deleteTeacherCourse(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (e) {}
}
</script>
