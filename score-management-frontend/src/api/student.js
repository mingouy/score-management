import request from './request'

export function getStudentInfo() {
  return request.get('/student/info')
}

export function updateStudentInfo(data) {
  return request.put('/student/info', data)
}
