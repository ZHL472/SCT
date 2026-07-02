<template>
  <view class="order-page">
    <view class="scenic-header" v-if="scenic">
      <image :src="scenic.coverUrl" mode="aspectFill" class="cover" />
      <text class="scenic-name">{{ scenic.name }}</text>
    </view>
    <view class="combo-list">
      <view
        v-for="item in combos"
        :key="item.id"
        class="combo-card"
        :class="{ active: selected === item.id }"
        @tap="selectCombo(item.id)"
      >
        <text class="combo-name">{{ item.name }}</text>
        <text class="combo-desc">{{ item.description }}</text>
        <view class="combo-meta">
          <text class="duration">{{ item.duration }}分钟</text>
          <text class="price">¥{{ item.price }}</text>
        </view>
      </view>
    </view>
    <view class="action-bar" v-if="selected">
      <button class="btn-pay" @tap="submitOrder">立即下单</button>
    </view>
  </view>
</template>

<script>
import { getComboList, createOrder } from '@/utils/api'

export default {
  data() {
    return {
      scenicId: null,
      scenic: null,
      combos: [],
      selected: null,
    }
  },
  onLoad(options) {
    this.scenicId = options.scenicId
    this.loadCombos()
  },
  methods: {
    async loadCombos() {
      this.combos = await getComboList(this.scenicId)
    },
    selectCombo(id) {
      this.selected = id
    },
    async submitOrder() {
      try {
        uni.showLoading({ title: '创建订单中...' })
        const order = await createOrder({
          scenicId: this.scenicId,
          comboId: this.selected,
        })
        uni.hideLoading()
        // 调起微信支付
        const payParams = order.payParams
        uni.requestPayment({
          ...payParams,
          success: () => {
            uni.navigateTo({ url: `/pages/player/player?orderId=${order.orderId}` })
          },
          fail: () => {
            uni.showToast({ title: '支付取消', icon: 'none' })
          }
        })
      } catch (e) {
        uni.hideLoading()
        uni.showToast({ title: e.message, icon: 'none' })
      }
    }
  }
}
</script>
