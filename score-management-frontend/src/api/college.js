import request from './request'

export function getCollegePage(params) {
  return request.get('/admin/college/page', { params })
}

export function getCollegeList() {
  return request.get('/admin/college/list')
}

export function addCollege(data) {
  return request.post('/admin/college', data)
}

export function updateCollege(data) {
  return request.put('/admin/college', data)
}

export function deleteCollege(id) {
  return request.delete('/admin/college/' + id)
}
