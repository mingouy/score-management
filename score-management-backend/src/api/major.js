import request from '../utils/request'

export function getMajorPage(params) {
    return request.get('/admin/major/page', { params })
}

export function getMajorList(params) {
    return request.get('/admin/major/list', { params })
}

export function addMajor(data) {
    return request.post('/admin/major', data)
}

export function updateMajor(data) {
    return request.put('/admin/major', data)
}

export function deleteMajor(id) {
    return request.delete(`/admin/major/${id}`)
}