<template>
  <view class="ds">
    <view class="ds-row"><text class="ds-label">编号</text><text>{{info.sn}}</text></view>
    <view class="ds-row"><text class="ds-label">电量</text>
      <view class="bar"><view class="bar-fill" :style="{width: info.battery+'%', background: batColor}"/></view>
      <text>{{info.battery}}%</text>
    </view>
    <view class="ds-row"><text class="ds-label">状态</text><text :class="'st-'+info.status">{{statusText}}</text></view>
  </view>
</template>
<script>
const STATUS_MAP = { IDLE: '空闲', ASSIGNED: '已分配', FLYING: '飞行中', CHARGING: '充电中', OFFLINE: '离线' }
export default {
  props: { info: { type: Object, default: () => ({}) } },
  computed: {
    statusText() { return STATUS_MAP[this.info.status] || this.info.status },
    batColor() { return this.info.battery > 50 ? '#4caf50' : this.info.battery > 20 ? '#ff9800' : '#f44336' }
  }
}
</script>
<style scoped>
.ds { background: #f5f5f5; border-radius: 12rpx; padding: 20rpx; }
.ds-row { display: flex; align-items: center; margin-bottom: 12rpx; font-size: 26rpx; }
.ds-label { width: 100rpx; color: #888; }
.bar { flex: 1; height: 12rpx; background: #e0e0e0; border-radius: 6rpx; margin: 0 12rpx; }
.bar-fill { height: 100%; border-radius: 6rpx; transition: width .3s; }
.st-FLYING { color: #1976d2; } .st-OFFLINE { color: #999; }
</style>
