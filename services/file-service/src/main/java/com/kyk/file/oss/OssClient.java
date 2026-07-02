package com.kyk.file.oss;

import com.aliyun.oss.OSS;
import com.aliyun.oss.OSSClientBuilder;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import javax.annotation.PreDestroy;
import java.io.InputStream;
import java.net.URL;
import java.util.Date;

@Component
public class OssClient {

    @Value("${oss.endpoint}") private String endpoint;
    @Value("${oss.access-key}") private String accessKey;
    @Value("${oss.secret-key}") private String secretKey;
    @Value("${oss.bucket}") private String bucket;

    private OSS client;

    @PostConstruct
    public void init() {
        client = new OSSClientBuilder().build(endpoint, accessKey, secretKey);
    }

    public String upload(String key, InputStream input) {
        client.putObject(bucket, key, input);
        return key;
    }

    public URL generatePresignedUrl(String key, int expireMinutes) {
        Date expiration = new Date(System.currentTimeMillis() + expireMinutes * 60 * 1000L);
        return client.generatePresignedUrl(bucket, key, expiration);
    }

    @PreDestroy
    public void destroy() {
        if (client != null) client.shutdown();
    }
}
