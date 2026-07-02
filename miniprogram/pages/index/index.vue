<template>
  <view class="container">
    <swiper :indicator-dots="true" :autoplay="true" :interval="4000" class="banner">
      <swiper-item v-for="s in scenics" :key="s.id">
        <image :src="s.cover" mode="aspectFill" class="banner-img"/>
      </swiper-item>
    </swiper>
    <view class="section-title">热门景区</view>
    <view class="scenic-grid">
      <view class="scenic-card" v-for="s in scenics" :key="s.id" @tap="goScenic(s.id)">
        <image :src="s.thumb" mode="aspectFill" class="card-img"/>
        <text class="card-name">{{s.name}}</text>
        <text class="card-price">¥{{s.minPrice}}起</text>
      </view>
    </view>
    <view class="scan-btn" @tap="scanQR">
      <image src="/static/icons/scan.png" class="scan-icon"/>
      <text>扫码飞行</text>
    </view>
  </view>
</template>
<script>
import { getScenicList } from '@/utils/api.js'
export default {
  data() { return { scenics: [] } },
  onLoad() { this.loadScenics() },
  methods: {
    async loadScenics() {
      const res = await getScenicList()
      this.scenics = res.data || []
    },
    goScenic(id) { uni.navigateTo({ url: `/pages/order/order?scenicId=${id}` }) },
    scanQR() {
      uni.scanCode({
        scanType: ['qrCode'],
        success: (r) => {
          const params = this.parseQR(r.result)
          if (params.scenicId && params.comboId) {
            uni.navigateTo({ url: `/pages/order/order?scenicId=${params.scenicId}&comboId=${params.comboId}` })
          }
        }
      })
    },
    parseQR(raw) {
      try {
        const url = new URL(raw)
        return Object.fromEntries(url.searchParams)
      } catch { return {} }
    }
  }
}
</script>
<style scoped>
.container { padding: 0; }
.banner { height: 360rpx; }
.banner-img { width: 100%; height: 360rpx; }
.section-title { font-size: 32rpx; font-weight: 600; padding: 24rpx 32rpx 12rpx; }
.scenic-grid { display: flex; flex-wrap: wrap; padding: 0 16rpx; }
.scenic-card { width: 50%; padding: 16rpx; box-sizing: border-box; }
.card-img { width: 100%; height: 220rpx; border-radius: 12rpx; }
.card-name { display: block; font-size: 28rpx; margin-top: 8rpx; }
.card-price { display: block; font-size: 24rpx; color: #e64a19; }
.scan-btn { position: fixed; bottom: 60rpx; right: 40rpx; background: #1976d2; color: #fff; display: flex; align-items: center; padding: 20rpx 32rpx; border-radius: 48rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,.2); }
.scan-icon { width: 40rpx; height: 40rpx; margin-right: 12rpx; }
</style>
