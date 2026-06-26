import request from './request'

export function getUserPage(params) {
  return request.get('/admin/user/page', { params })
}

export function addUser(data) {
  return request.post('/admin/user', data)
}

export function updateUser(data) {
  return request.put('/admin/user', data)
}

export function deleteUser(id) {
  return request.delete('/admin/user/' + id)
}

export function switchUserStatus(id, status) {
  return request.put('/admin/user/status/' + id, null, { params: { status } })
}

export function getUserDetail(id) {
  return request.get('/admin/user/' + id)
}

export function resetUserPassword(id) {
  return request.put('/admin/user/resetPassword/' + id)
}
