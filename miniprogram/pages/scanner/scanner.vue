<template>
  <view class="scanner-page">
    <camera
      v-if="cameraReady"
      device-position="back"
      flash="auto"
      class="camera-view"
    />
    <view class="scan-overlay">
      <view class="scan-frame" />
      <text class="scan-tip">扫描景区二维码开始体验</text>
    </view>
  </view>
</template>

<script>
export default {
  data() {
    return { cameraReady: false }
  },
  onReady() {
    this.cameraReady = true
    this.startScan()
  },
  methods: {
    startScan() {
      uni.scanCode({
        onlyFromCamera: true,
        scanType: ['qrCode'],
        success: (res) => {
          const url = new URL(res.result)
          const scenicId = url.searchParams.get('sid')
          if (scenicId) {
            uni.navigateTo({ url: `/pages/order/order?scenicId=${scenicId}` })
          } else {
            uni.showToast({ title: '无效二维码', icon: 'none' })
          }
        },
        fail: () => {
          uni.showToast({ title: '扫码失败', icon: 'none' })
        }
      })
    }
  }
}
</script>
