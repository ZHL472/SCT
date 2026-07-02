<template>
  <view class="player-wrap">
    <live-player :src="streamUrl" mode="live" autoplay objectFit="fillCrop"
      class="live-view" @statechange="onState" @error="onErr"/>
    <view class="overlay-bar">
      <text class="status-dot" :class="{live: isLive}"/>
      <text class="status-text">{{isLive ? '直播中' : '连接中...'}}</text>
      <text class="elapsed">{{formatTime(elapsed)}}</text>
    </view>
    <view class="telemetry" v-if="telemetry">
      <text>ALT {{telemetry.alt}}m</text>
      <text>SPD {{telemetry.speed}}m/s</text>
      <text>BAT {{telemetry.battery}}%</text>
    </view>
  </view>
</template>
<script>
export default {
  props: ['orderNo'],
  data() {
    return { streamUrl: '', isLive: false, elapsed: 0, telemetry: null, _timer: null }
  },
  onLoad(opts) {
    this.streamUrl = `rtmp://srs.kanyikan.example/live/${opts.orderNo || this.orderNo}`
    this._timer = setInterval(() => { if (this.isLive) this.elapsed++ }, 1000)
  },
  onUnload() { clearInterval(this._timer) },
  methods: {
    onState(e) { this.isLive = e.detail.code === 2004 },
    onErr(e) { console.error('[player:err]', e.detail) },
    formatTime(s) {
      const m = Math.floor(s / 60); const sec = s % 60
      return `${String(m).padStart(2,'0')}:${String(sec).padStart(2,'0')}`
    }
  }
}
</script>
<style scoped>
.player-wrap { position: relative; width: 100vw; height: 100vh; background: #000; }
.live-view { width: 100%; height: 100%; }
.overlay-bar { position: absolute; top: 0; left: 0; right: 0; display: flex; align-items: center; padding: 80rpx 32rpx 24rpx; background: linear-gradient(180deg, rgba(0,0,0,.6) 0%, transparent 100%); color: #fff; }
.status-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: #999; margin-right: 12rpx; }
.status-dot.live { background: #f44336; }
.elapsed { margin-left: auto; font-variant-numeric: tabular-nums; }
.telemetry { position: absolute; bottom: 40rpx; left: 32rpx; display: flex; gap: 24rpx; color: #fff; font-size: 24rpx; text-shadow: 0 1rpx 4rpx rgba(0,0,0,.8); }
</style>
