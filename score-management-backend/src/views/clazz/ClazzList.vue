<template>
  <div class="page-container">
    <el-card>
      <div class="search-bar">
        <el-select v-model="searchForm.majorId" placeholder="请选择专业" style="width: 180px" clearable>
          <el-option v-for="item in majorList" :key="item.id" :label="item.majorName" :value="item.id" />
        </el-select>
        <el-input v-model="searchForm.keyword" placeholder="请输入班级名称" style="width: 200px" clearable />
        <el-button type="primary" @click="getList">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
        <el-button type="success" style="margin-left: auto" @click="handleAdd">新增班级</el-button>
      </div>

      <el-table :data="tableData" border stripe style="width: 100%; margin-top: 15px">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="clazzName" label="班级名称" />
        <el-table-column prop="majorId" label="所属专业ID" width="120" />
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="scope">
            <el-button size="small" type="primary" link @click="handleEdit(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" link @click="handleDelete(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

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

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="班级名称" prop="clazzName">
          <el-input v-model="form.clazzName" placeholder="请输入班级名称" />
        </el-form-item>
        <el-form-item label="所属专业" prop="majorId">
          <el-select v-model="form.majorId" placeholder="请选择专业" style="width: 100%">
            <el-option v-for="item in majorList" :key="item.id" :label="item.majorName" :value="item.id" />
          </el-select>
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
import { getClazzPage, addClazz, updateClazz, deleteClazz } from '../../api/clazz'
import { getMajorList } from '../../api/major'

const formRef = ref()
const tableData = ref([])
const majorList = ref([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增班级')
const isEdit = ref(false)

const searchForm = reactive({
  keyword: '',
  majorId: null
})

const pagination = reactive({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const form = reactive({
  id: null,
  clazzName: '',
  majorId: null
})

const rules = {
  clazzName: [{ required: true, message: '请输入班级名称', trigger: 'blur' }],
  majorId: [{ required: true, message: '请选择专业', trigger: 'change' }]
}

const getMajorOptions = () => {
  getMajorList().then(res => {
    majorList.value = res.data
  })
}

const getList = () => {
  getClazzPage({ ...pagination, ...searchForm }).then(res => {
    tableData.value = res.data.records
    pagination.total = res.data.total
  })
}

const resetSearch = () => {
  searchForm.keyword = ''
  searchForm.majorId = null
  pagination.pageNum = 1
  getList()
}

const handleAdd = () => {
  isEdit.value = false
  dialogTitle.value = '新增班级'
  form.id = null
  form.clazzName = ''
  form.majorId = null
  dialogVisible.value = true
}

const handleEdit = (row) => {
  isEdit.value = true
  dialogTitle.value = '编辑班级'
  form.id = row.id
  form.clazzName = row.clazzName
  form.majorId = row.majorId
  dialogVisible.value = true
}

const submitForm = () => {
  formRef.value.validate((valid) => {
    if (!valid) return
    const api = isEdit.value ? updateClazz : addClazz
    api(form).then(() => {
      ElMessage.success(isEdit.value ? '修改成功' : '新增成功')
      dialogVisible.value = false
      getList()
    })
  })
}

const handleDelete = (row) => {
  ElMessageBox.confirm('确定要删除该班级吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    deleteClazz(row.id).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

onMounted(() => {
  getMajorOptions()
  getList()
})
</script>

<style scoped>
.page-container { padding: 0; }
.search-bar { display: flex; gap: 10px; align-items: center; }
</style>