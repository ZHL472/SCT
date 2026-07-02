package com.kyk.msg.template;

import java.util.HashMap;
import java.util.Map;

public class WxTemplateMsg {
    private String touser;
    private String templateId;
    private String page;
    private Map<String, Map<String, String>> data = new HashMap<>();

    public WxTemplateMsg(String touser, String templateId) {
        this.touser = touser;
        this.templateId = templateId;
    }

    public WxTemplateMsg addField(String key, String value) {
        Map<String, String> field = new HashMap<>();
        field.put("value", value);
        data.put(key, field);
        return this;
    }

    public WxTemplateMsg setPage(String page) {
        this.page = page;
        return this;
    }

    public String getTouser() { return touser; }
    public String getTemplateId() { return templateId; }
    public String getPage() { return page; }
    public Map<String, Map<String, String>> getData() { return data; }
}
