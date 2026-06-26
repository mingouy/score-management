import request from './request'

export function getTeacherCoursePage(params) {
  return request.get('/admin/teacherCourse/page', { params })
}

export function getTeacherCourseList(params) {
  return request.get('/admin/teacherCourse/list', { params })
}

export function addTeacherCourse(data) {
  return request.post('/admin/teacherCourse', data)
}

export function deleteTeacherCourse(id) {
  return request.delete('/admin/teacherCourse/' + id)
}
