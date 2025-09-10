package ai.songb.oteljavaagent;

import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/order")
public class OrderController {

    @GetMapping("/{id}")
    public Order getOrder(@PathVariable Long id) {
        // 模拟返回一个Order对象
        return new Order(
            id,
            "ORD" + System.currentTimeMillis(),
            "张三",
            99.99,
            "PENDING"
        );
    }
}