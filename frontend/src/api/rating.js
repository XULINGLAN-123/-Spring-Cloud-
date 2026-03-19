import request from './request'

export function rateMovie(movieId, rating) {
  return request.post('/ratings', null, { params: { movieId, rating } })
}

export function getMyRatings() {
  return request.get('/ratings/my')
}
