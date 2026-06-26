<template>
  <div class="page-container">
    <el-card>
      <!-- 搜索栏 -->
      <div class="search-bar">
        <el-input v-model="searchForm.keyword" placeholder="请输入学院名称" style="width: 200px" clearable />
        <el-button type="primary" @click="getList">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
        <el-button type="success" style="margin-left: auto" @click="handleAdd">新增学院</el-button>
      </div>

      <!-- 数据表格 -->
      <el-table :data="tableData" border stripe style="width: 100%; margin-top: 15px">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="collegeName" label="学院名称" />
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="scope">
            <el-button size="small" type="primary" link @click="handleEdit(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" link @click="handleDelete(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <el-pagination
          v-model:current-page="pagination.pageNum"
          v-model:page-size="pagination.pageSize"
          :total="pagination.total"
          style="margin-top: 15px; justify-content: flex-end"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="getList"
          @current-change="getList"
      />
    </el-card>

    <!-- 新增/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="学院名称" prop="collegeName">
          <el-input v-model="form.collegeName" placeholder="请输入学院名称" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getCollegePage, addCollege, updateCollege, deleteCollege } from '../../api/college'

const formRef = ref()
const tableData = ref([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增学院')
const isEdit = ref(false)

const searchForm = reactive({
  keyword: ''
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const form = reactive({
  id: null,
  collegeName: ''
})

const rules = {
  collegeName: [{ required: true, message: '请输入学院名称', trigger: 'blur' }]
}

// 查询列表
const getList = () => {
  getCollegePage({ ...pagination, ...searchForm }).then(res => {
    tableData.value = res.data.records
    pagination.total = res.data.total
  })
}

// 重置搜索
const resetSearch = () => {
  searchForm.keyword = ''
  pagination.pageNum = 1
  getList()
}

// 新增
const handleAdd = () => {
  isEdit.value = false
  dialogTitle.value = '新增学院'
  form.id = null
  form.collegeName = ''
  dialogVisible.value = true
}

// 编辑
const handleEdit = (row) => {
  isEdit.value = true
  dialogTitle.value = '编辑学院'
  form.id = row.id
  form.collegeName = row.collegeName
  dialogVisible.value = true
}

// 提交
const submitForm = () => {
  formRef.value.validate((valid) => {
    if (!valid) return
    const api = isEdit.value ? updateCollege : addCollege
    api(form).then(() => {
      ElMessage.success(isEdit.value ? '修改成功' : '新增成功')
      dialogVisible.value = false
      getList()
    })
  })
}

// 删除
const handleDelete = (row) => {
  ElMessageBox.confirm('确定要删除该学院吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    deleteCollege(row.id).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

onMounted(() => {
  getList()
})
</script>

<style scoped>
.page-container { padding: 0; }
.search-bar { display: flex; gap: 10px; align-items: center; }
</style>