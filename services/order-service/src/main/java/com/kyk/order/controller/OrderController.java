package com.kyk.order.controller;

import com.kyk.order.service.impl.OrderServiceImpl;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/orders")
public class OrderController {

    private final OrderServiceImpl orderService;

    public OrderController(OrderServiceImpl orderService) {
        this.orderService = orderService;
    }

    @PostMapping
    public Object create(@RequestParam Long userId,
                         @RequestParam Long comboId,
                         @RequestParam Long scenicId) {
        return orderService.createOrder(userId, comboId, scenicId);
    }

    @PostMapping("/wxpay/notify")
    public String wxPayNotify(@RequestBody String xmlBody) {
        // WxPayCallbackParser.parse(xmlBody)...
        return "<xml><return_code>SUCCESS</return_code></xml>";
    }

    @GetMapping("/{orderNo}/status")
    public Object queryStatus(@PathVariable String orderNo) {
        return null; // orderService.queryByOrderNo(orderNo)
    }
}
