import request from './request'

export function getMyCourses(params) {
  return request.get('/teacher/courses', { params })
}

export function getStudents(params) {
  return request.get('/teacher/students', { params })
}
