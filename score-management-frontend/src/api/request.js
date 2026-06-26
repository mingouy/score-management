import axios from 'axios'
import { ElMessage } from 'element-plus'

const request = axios.create({
  baseURL: '/api',
  timeout: 15000,
  paramsSerializer: { serialize: p => serializeParams(p) }
})

function serializeParams(params) {
  if (!params) return ''
  const parts = []
  for (const [k, v] of Object.entries(params)) {
    if (v === null || v === undefined || v === '') continue
    parts.push(encodeURIComponent(k) + '=' + encodeURIComponent(v))
  }
  return parts.join('&')
}

request.interceptors.request.use(config => {
  const user = JSON.parse(localStorage.getItem('userInfo') || '{}')
  if (user.token) {
    config.headers.Authorization = 'Bearer ' + user.token
  }
  return config
})

request.interceptors.response.use(
  response => {
    const res = response.data
    if (res.code === 200) {
      return res
    }
    ElMessage.error(res.message || '请求失败')
    return Promise.reject(new Error(res.message || '请求失败'))
  },
  error => {
    if (error.response) {
      if (error.response.status === 401) {
        localStorage.removeItem('userInfo')
        window.location.href = '/#/login'
        return Promise.reject(error)
      }
      const data = error.response.data
      if (data && data.message) {
        ElMessage.error(data.message)
        return Promise.reject(new Error(data.message))
      }
    }
    ElMessage.error(error.message || '网络错误')
    return Promise.reject(error)
  }
)

export function get(url, params) { return request.get(url, { params }) }
export function post(url, data) { return request.post(url, data) }
export function put(url, data) { return request.put(url, data) }

export default request
