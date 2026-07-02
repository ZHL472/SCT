package com.kyk.file.controller;

import com.kyk.file.oss.OssClient;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/files")
public class FileController {
    private final OssClient ossClient;
    public FileController(OssClient ossClient) { this.ossClient = ossClient; }

    @PostMapping("/upload")
    public Object upload(@RequestParam("file") MultipartFile file,
                         @RequestParam(defaultValue = "raw") String bucket) {
        String key = ossClient.upload(file, bucket);
        return java.util.Collections.singletonMap("key", key);
    }

    @GetMapping("/presign")
    public Object presign(@RequestParam String key, @RequestParam(defaultValue = "3600") int expireSec) {
        String url = ossClient.generatePresignedUrl(key, expireSec);
        return java.util.Collections.singletonMap("url", url);
    }
}
