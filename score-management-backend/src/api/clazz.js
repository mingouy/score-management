import request from '../utils/request'

export function getClazzPage(params) {
    return request.get('/admin/clazz/page', { params })
}

export function getClazzList(params) {
    return request.get('/admin/clazz/list', { params })
}

export function addClazz(data) {
    return request.post('/admin/clazz', data)
}

export function updateClazz(data) {
    return request.put('/admin/clazz', data)
}

export function deleteClazz(id) {
    return request.delete(`/admin/clazz/${id}`)
}