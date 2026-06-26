import request from '../utils/request'

// 分页查询
export function getCollegePage(params) {
    return request.get('/admin/college/page', { params })
}

// 查询所有学院（下拉选单）
export function getCollegeList() {
    return request.get('/admin/college/list')
}

// 新增学院
export function addCollege(data) {
    return request.post('/admin/college', data)
}

// 修改学院
export function updateCollege(data) {
    return request.put('/admin/college', data)
}

// 删除学院
export function deleteCollege(id) {
    return request.delete(`/admin/college/${id}`)
}