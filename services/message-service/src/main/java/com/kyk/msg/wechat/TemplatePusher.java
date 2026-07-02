package com.kyk.msg.wechat;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import java.util.Map;

@Component
public class TemplatePusher {
    private static final Logger log = LoggerFactory.getLogger(TemplatePusher.class);

    public boolean push(String openId, String templateId, Map<String, String> data, String page) {
        // HttpUtil.post("https://api.weixin.qq.com/cgi-bin/message/subscribe/send"...)
        log.info("[wx:push] openId={} tpl={}", openId, templateId);
        return true;
    }
}
