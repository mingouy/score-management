<template>
  <el-card>
    <div style="margin-bottom: 16px; display: flex; gap: 12px">
      <el-button type="primary" @click="showDialog()">提交申诉</el-button>
    </div>
    <el-table :data="appealList" border stripe v-loading="loading">
      <el-table-column prop="courseName" label="课程" />
      <el-table-column prop="totalScore" label="成绩" width="80" />
      <el-table-column prop="reason" label="申诉理由" min-width="200" show-overflow-tooltip />
      <el-table-column prop="createTime" label="提交时间" width="180" />
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : row.status === 2 ? 'danger' : 'warning'">
            {{ row.status === 1 ? '已通过' : row.status === 2 ? '已驳回' : '待处理' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="reply" label="回复" min-width="160" show-overflow-tooltip />
    </el-table>

    <el-dialog v-model="dialogVisible" title="提交成绩申诉" width="400px">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="选课" prop="scoreId">
          <el-select v-model="form.scoreId" style="width: 100%">
            <el-option v-for="s in myScoreOptions" :key="s.id" :label="s.courseName + ' (' + s.totalScore + '分)'" :value="s.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="申诉理由" prop="reason">
          <el-input v-model="form.reason" type="textarea" :rows="4" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSave">提交</el-button>
      </template>
    </el-dialog>
  </el-card>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getMyAppeals, addAppeal } from '../../api/appeal'
import { getMyScores } from '../../api/score'

const loading = ref(false)
const appealList = ref([])
const myScoreOptions = ref([])
const dialogVisible = ref(false)
const formRef = ref(null)
const form = reactive({ scoreId: null, reason: '' })
const rules = {
  scoreId: [{ required: true, message: '请选择课程', trigger: 'change' }],
  reason: [{ required: true, message: '请输入申诉理由', trigger: 'blur' }]
}

onMounted(() => fetchData())

async function fetchData() {
  loading.value = true
  const [aRes, sRes] = await Promise.all([getMyAppeals(), getMyScores()])
  appealList.value = aRes.data
  myScoreOptions.value = sRes.data
  loading.value = false
}

function showDialog() {
  form.scoreId = null; form.reason = ''
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  try {
    await addAppeal(form)
    ElMessage.success('申诉已提交')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}
</script>
