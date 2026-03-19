import request from './request'

export function login(data) {
  return request.post('/auth/login', data)
}

export function sendCode(phone) {
  return request.post('/auth/sendCode', null, { params: { phone } })
}

export function checkCode(phone, code) {
  return request.post('/auth/checkCode', null, { params: { phone, code } })
}

export function register(data) {
  return request.post('/auth/register', data)
}
