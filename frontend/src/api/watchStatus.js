import request from './request'

export function getWatchStatus(movieId) {
  return request.get('/watchStatus', { params: { movieId } })
}

export function setWatchStatus(movieId, watched) {
  return request.post('/watchStatus', null, { params: { movieId, watched } })
}

