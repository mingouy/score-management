import request from '../utils/request'

export function getSemesterPage(params) {
    return request.get('/admin/semester/page', { params })
}

export function getSemesterList() {
    return request.get('/admin/semester/list')
}

export function addSemester(data) {
    return request.post('/admin/semester', data)
}

export function updateSemester(data) {
    return request.put('/admin/semester', data)
}

export function deleteSemester(id) {
    return request.delete(`/admin/semester/${id}`)
}