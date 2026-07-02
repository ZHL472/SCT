// telemetry_<sn_prefix> collection 索引和验证规则
db.createCollection("telemetry_KYK_SN00", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sn", "ts", "lat", "lon", "alt"],
      properties: {
        sn: { bsonType: "string" },
        ts: { bsonType: "long" },
        lat: { bsonType: "double", minimum: -90, maximum: 90 },
        lon: { bsonType: "double", minimum: -180, maximum: 180 },
        alt: { bsonType: "double" },
        battery: { bsonType: "int", minimum: 0, maximum: 100 },
        mode: { enum: ["MANUAL", "AUTO", "RTH", "LAND", "GUIDED"] }
      }
    }
  }
});

db.telemetry_KYK_SN00.createIndex({ "sn": 1, "ts": -1 }, { name: "idx_sn_ts" });
db.telemetry_KYK_SN00.createIndex({ "ts": 1 }, { expireAfterSeconds: 2592000, name: "ttl_30d" });
