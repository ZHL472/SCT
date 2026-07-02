package com.kyk.order.domain.entity;

import com.baomidou.mybatisplus.annotation.*;
import com.kyk.order.domain.enums.OrderEvent;
import com.kyk.order.domain.enums.OrderStatus;
import java.time.LocalDateTime;

@TableName("t_order_state_log")
public class OrderStateLog {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long orderId;
    private String fromState;
    private String toState;
    private String event;
    private String operator;
    private String detail;
    private LocalDateTime createTime;

    public static OrderStateLog of(Long orderId, OrderStatus from, OrderStatus to,
                                   OrderEvent event, String operator) {
        OrderStateLog log = new OrderStateLog();
        log.orderId = orderId;
        log.fromState = from.getCode();
        log.toState = to.getCode();
        log.event = event.getCode();
        log.operator = operator;
        return log;
    }
}
