import request from './request'

export function getAdminMovies(params) {
  return request.get('/admin/movies', { params })
}

export function createMovie(data) {
  return request.post('/admin/movies', data)
}

export function updateMovie(id, data) {
  return request.put(`/admin/movies/${id}`, data)
}

export function deleteMovie(id) {
  return request.delete(`/admin/movies/${id}`)
}

