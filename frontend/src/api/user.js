import request from './request'

export function getMe() {
  return request.get('/users/me')
}

export function updateMe(data) {
  return request.put('/users/me', data)
}

export function getMyCommentedMovies() {
  return request.get('/users/me/commented-movies')
}

export function getPublicUser(userId) {
  return request.get(`/users/${userId}/public`)
}

export function getPublicCommentedMovies(userId) {
  return request.get(`/users/${userId}/commented-movies`)
}

