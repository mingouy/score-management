import request from '../utils/request'

export function getCoursePage(params) {
    return request.get('/admin/course/page', { params })
}

export function getCourseList() {
    return request.get('/admin/course/list')
}

export function addCourse(data) {
    return request.post('/admin/course', data)
}

export function updateCourse(data) {
    return request.put('/admin/course', data)
}

export function deleteCourse(id) {
    return request.delete(`/admin/course/${id}`)
}