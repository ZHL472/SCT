<template>
  <view class="gallery">
    <view class="tabs">
      <text :class="{active: tab==='photo'}" @tap="tab='photo'">照片</text>
      <text :class="{active: tab==='video'}" @tap="tab='video'">视频</text>
    </view>
    <view class="grid" v-if="tab==='photo'">
      <image v-for="(p,i) in photos" :key="i" :src="p.thumb" mode="aspectFill"
        class="thumb" @tap="preview(i)"/>
    </view>
    <view class="list" v-else>
      <view class="video-item" v-for="v in videos" :key="v.id" @tap="playVideo(v)">
        <image :src="v.cover" mode="aspectFill" class="video-cover"/>
        <view class="video-meta">
          <text class="video-title">{{v.title}}</text>
          <text class="video-dur">{{v.duration}}</text>
        </view>
      </view>
    </view>
  </view>
</template>
<script>
import { getDeliveryList } from '@/utils/api.js'
export default {
  data() { return { tab: 'video', photos: [], videos: [] } },
  onLoad(opts) { this.load(opts.orderNo) },
  methods: {
    async load(orderNo) {
      const res = await getDeliveryList(orderNo)
      this.photos = (res.data || []).filter(d => d.type === 'photo')
      this.videos = (res.data || []).filter(d => d.type === 'video')
    },
    preview(idx) { uni.previewImage({ current: idx, urls: this.photos.map(p => p.url) }) },
    playVideo(v) { uni.navigateTo({ url: `/pages/player/player?url=${encodeURIComponent(v.url)}` }) }
  }
}
</script>
<style scoped>
.gallery { padding: 24rpx; }
.tabs { display: flex; gap: 32rpx; margin-bottom: 24rpx; font-size: 30rpx; }
.tabs text { padding-bottom: 8rpx; color: #666; }
.tabs text.active { color: #1976d2; border-bottom: 4rpx solid #1976d2; }
.grid { display: flex; flex-wrap: wrap; gap: 8rpx; }
.thumb { width: calc(33.33% - 6rpx); height: 220rpx; border-radius: 8rpx; }
.video-item { display: flex; margin-bottom: 20rpx; }
.video-cover { width: 240rpx; height: 160rpx; border-radius: 8rpx; flex-shrink: 0; }
.video-meta { margin-left: 20rpx; display: flex; flex-direction: column; justify-content: center; }
.video-title { font-size: 28rpx; }
.video-dur { font-size: 24rpx; color: #999; margin-top: 8rpx; }
</style>
