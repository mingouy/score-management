<template>
  <el-card>
    <div style="margin-bottom: 16px; display: flex; gap: 12px">
      <el-select v-model="statusFilter" placeholder="状态" clearable @change="search" style="width: 160px">
        <el-option label="待处理" :value="0" />
        <el-option label="已通过" :value="1" />
        <el-option label="已驳回" :value="2" />
      </el-select>
      <el-button type="primary" @click="search">刷新</el-button>
    </div>
    <div v-if="total > 0" style="margin-bottom: 12px; color: #999; font-size: 13px">共 {{ total }} 条记录</div>
    <el-table :data="tableData" border stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="studentName" label="学生" width="100" />
      <el-table-column prop="courseName" label="课程" min-width="120" />
      <el-table-column prop="totalScore" label="成绩" width="80" align="center">
        <template #default="{ row }">
          <span :style="{ color: row.totalScore < 60 ? '#f56c6c' : '#333' }">{{ row.totalScore }}</span>
        </template>
      </el-table-column>
      <el-table-column prop="reason" label="申诉理由" min-width="200" show-overflow-tooltip />
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : row.status === 2 ? 'danger' : 'warning'">
            {{ row.status === 1 ? '已通过' : row.status === 2 ? '已驳回' : '待处理' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="reply" label="回复" min-width="160" show-overflow-tooltip />
      <el-table-column prop="createTime" label="申诉时间" width="180" />
      <el-table-column label="操作" width="200">
        <template #default="{ row }">
          <el-button size="small" type="primary" :disabled="row.status !== 0" @click="handleRow(row)">处理</el-button>
        </template>
      </el-table-column>
    </el-table>
    <div style="margin-top: 16px; display: flex; justify-content: center">
      <el-pagination v-model:current-page="pageNum" v-model:page-size="pageSize" :total="total"
        layout="total, prev, pager, next" background @current-change="fetchData" />
    </div>

    <el-dialog v-model="dialogVisible" title="处理申诉" width="400px">
      <el-form label-width="80px">
        <el-form-item label="当前状态">
          <el-tag :type="currentRow?.status === 0 ? 'warning' : 'success'">
            {{ currentRow?.status === 0 ? '待处理' : '已处理' }}
          </el-tag>
        </el-form-item>
        <el-form-item label="申诉理由">
          <el-input :model-value="currentRow?.reason" disabled type="textarea" :rows="3" />
        </el-form-item>
        <el-form-item label="处理方式">
          <el-radio-group v-model="handleStatus">
            <el-radio :value="1">通过</el-radio>
            <el-radio :value="2">驳回</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="回复">
          <el-input v-model="reply" type="textarea" :rows="3" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSave">确定</el-button>
      </template>
    </el-dialog>
  </el-card>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getAppealPage, handleAppeal } from '../../api/appeal'

const statusFilter = ref(null)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const currentRow = ref(null)
const handleStatus = ref(1)
const reply = ref('')

onMounted(() => fetchData())

async function fetchData() {
  loading.value = true
  const res = await getAppealPage({ pageNum: pageNum.value, pageSize: pageSize.value, status: statusFilter.value })
  tableData.value = res.data.records
  total.value = res.data.total
  loading.value = false
}

function search() { pageNum.value = 1; fetchData() }

function handleRow(row) {
  currentRow.value = row
  handleStatus.value = 1
  reply.value = ''
  dialogVisible.value = true
}

async function handleSave() {
  try {
    await handleAppeal({ id: currentRow.value.id, status: handleStatus.value, reply: reply.value })
    ElMessage.success('处理成功')
    dialogVisible.value = false
    fetchData()
  } catch (e) {}
}
</script>
