// mongo kyk_telemetry --eval "load('create_indexes.js')"
db.drone_positions.createIndex({ sn: 1, ts: -1 }, { name: 'idx_sn_ts', background: true });
db.drone_positions.createIndex({ ts: 1 }, { expireAfterSeconds: 7776000, name: 'ttl_90d' });
db.flight_events.createIndex({ sn: 1, order_no: 1, ts: -1 }, { name: 'idx_sn_order_ts' });
db.flight_events.createIndex({ type: 1, ts: -1 }, { name: 'idx_type_ts', background: true });
db.pipeline_jobs.createIndex({ status: 1, created_at: 1 }, { name: 'idx_status_created' });
db.pipeline_jobs.createIndex({ order_no: 1 }, { unique: true, name: 'uidx_order' });
print('[kyk] indexes created');
