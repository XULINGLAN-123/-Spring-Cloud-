import request from './request'

export function getReviews(movieId) {
  return request.get('/reviews', { params: { movieId } })
}

export function addReview(movieId, content) {
  return request.post('/reviews', null, { params: { movieId, content } })
}
