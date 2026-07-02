const BASE_URL = 'https://api.kanyikan.example.com/api'

const request = (url, method, data, needAuth = true) => {
  return new Promise((resolve, reject) => {
    const header = { 'Content-Type': 'application/json' }
    if (needAuth) {
      const token = uni.getStorageSync('token')
      if (token) header['Authorization'] = 'Bearer ' + token
    }
    uni.request({
      url: BASE_URL + url,
      method,
      data,
      header,
      success: (res) => {
        if (res.statusCode === 401) {
          uni.navigateTo({ url: '/pages/login/login' })
          reject(new Error('unauthorized'))
          return
        }
        if (res.data.code === 0) {
          resolve(res.data.data)
        } else {
          reject(new Error(res.data.msg || 'request failed'))
        }
      },
      fail: reject
    })
  })
}

export const wxLogin = (code) => request('/user/wx/login', 'POST', { code }, false)
export const getScenicList = (lat, lng) => request(`/order/scenic/list?lat=${lat}&lng=${lng}`, 'GET')
export const getComboList = (scenicId) => request(`/order/combo/list?scenicId=${scenicId}`, 'GET')
export const createOrder = (data) => request('/order/create', 'POST', data)
export const getOrderDetail = (orderId) => request(`/order/detail/${orderId}`, 'GET')
export const getOrderList = (page, size) => request(`/order/list?page=${page}&size=${size}`, 'GET')
export const getStreamUrl = (orderId) => request(`/scheduler/stream/${orderId}`, 'GET')
export const getProduct = (orderId) => request(`/file/product/${orderId}`, 'GET')
