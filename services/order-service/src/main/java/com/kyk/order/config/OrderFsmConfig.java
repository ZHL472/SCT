package com.kyk.order.config;

import com.kyk.order.domain.enums.OrderEvent;
import com.kyk.order.domain.enums.OrderStatus;
import com.kyk.order.fsm.OrderStateMachine;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OrderFsmConfig {

    @Bean
    public OrderStateMachine orderStateMachine() {
        OrderStateMachine fsm = new OrderStateMachine();
        fsm.setMaxRetry(3);
        fsm.setRetryBackoffMs(150);
        fsm.setTransitionAuditEnabled(true);
        return fsm;
    }
}
