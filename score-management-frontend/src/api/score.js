import request from './request'

export function getScorePage(params) {
  return request.get('/score/page', { params })
}

export function getScoreList(params) {
  return request.get('/score/list', { params })
}

export function saveScore(data) {
  return request.post('/score/save', data)
}

export function batchSaveScore(data) {
  return request.post('/score/batchSave', data)
}

export function submitScore(params) {
  return request.put('/score/submit', null, { params })
}

export function getMyScores(params) {
  return request.get('/score/myScores', { params })
}

export function getScoreStatistics(params) {
  return request.get('/score/statistics', { params })
}

export function getGpa(params) {
  return request.get('/score/gpa', { params })
}

export function getRanking(params) {
  return request.get('/score/ranking', { params })
}
