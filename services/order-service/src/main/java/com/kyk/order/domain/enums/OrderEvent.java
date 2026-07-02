package com.kyk.order.domain.enums;

public enum OrderEvent {
    PAY("pay"),
    CANCEL("cancel"),
    TIMEOUT("timeout"),
    DISPATCH("dispatch"),
    TAKEOFF("takeoff"),
    COMPLETE("complete"),
    UPLOAD("upload"),
    RENDER("render"),
    REFUND("refund"),
    ERROR("error");

    private final String code;

    OrderEvent(String code) { this.code = code; }
    public String getCode() { return code; }
}
