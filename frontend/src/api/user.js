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

