import request from './request'

export function getMovieList(params) {
  return request.get('/movies', { params })
}

export function getMovieDetail(id) {
  return request.get(`/movies/${id}`)
}

export function getRecommend() {
  return request.get('/recommend')
}

export function getGenres() {
  return request.get('/genres')
}
