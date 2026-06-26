import request from './request'

export function addAppeal(data) {
  return request.post('/appeal', data)
}

export function getMyAppeals() {
  return request.get('/appeal/my')
}

export function getAppealPage(params) {
  return request.get('/appeal/page', { params })
}

export function handleAppeal(params) {
  return request.put('/appeal/handle', null, { params })
}
