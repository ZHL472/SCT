<template>
  <view class="mask" v-if="visible" @tap.self="$emit('close')">
    <view class="modal">
      <text class="title">确认支付</text>
      <view class="row"><text>套餐</text><text>{{combo.name}}</text></view>
      <view class="row"><text>时长</text><text>{{combo.duration}}分钟</text></view>
      <view class="row price-row"><text>金额</text><text class="price">¥{{combo.price}}</text></view>
      <button class="pay-btn" @tap="$emit('confirm')" :loading="paying">微信支付</button>
    </view>
  </view>
</template>
<script>
export default {
  props: { visible: Boolean, combo: Object, paying: Boolean }
}
</script>
<style scoped>
.mask { position: fixed; inset: 0; background: rgba(0,0,0,.45); display: flex; align-items: flex-end; z-index: 999; }
.modal { width: 100%; background: #fff; border-radius: 24rpx 24rpx 0 0; padding: 40rpx 32rpx calc(env(safe-area-inset-bottom) + 32rpx); }
.title { font-size: 34rpx; font-weight: 600; display: block; margin-bottom: 32rpx; }
.row { display: flex; justify-content: space-between; padding: 16rpx 0; font-size: 28rpx; border-bottom: 1rpx solid #f0f0f0; }
.price-row { border: none; } .price { color: #e64a19; font-size: 36rpx; font-weight: 700; }
.pay-btn { margin-top: 32rpx; background: #07c160; color: #fff; border-radius: 48rpx; }
</style>
