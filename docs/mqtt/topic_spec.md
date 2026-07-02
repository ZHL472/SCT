# MQTT Topic 规范 v2.1

## 命名规则
`drone/{sn}/{type}`

| type | QoS | 方向 | payload |
|------|-----|------|---------|
| command | 2 | cloud→gcs | `{"cmd":"START_MISSION\|LAND\|RTH","route_id":?,"ts":long}` |
| telemetry | 1 | gcs→cloud | `{"lat":,"lon":,"alt":,"battery":,"vx":,"vy":,"vz":,"hdg":,"mode":,"ts":}` |
| status | 1 | gcs→cloud | `{"status":"IDLE\|ASSIGNED\|FLYING\|LANDING\|ERROR","detail":?,"ts":}` |
| heartbeat | 0 | 双向 | `{"ts":long}` |
| media | 1 | gcs→cloud | `{"file_key":,"size":,"duration":,"ts":}` |

## 超时与重传
- command ACK: T_timeout=5s, N_max=3
- heartbeat 间隔 5s, 超过 15s 标记离线
- telemetry 上报频率 1Hz (飞行中) / 0.2Hz (idle)
