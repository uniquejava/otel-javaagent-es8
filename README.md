
## ES 8

可以在ES8中创建3个data view, 分别查询3个维度的数据.

```shell
# 1. 看索引
curl -s "http://localhost:9200/_cat/indices"

# 2. 查你的服务日志
    curl -s "http://localhost:9200/.ds-logs-generic.otel-default-*/_search" \
      -H 'Content-Type: application/json' \
      -d '{"query":{"term":{"resource.attributes.service.name":"order-service"}},"size":1}' | jq .
      
# 3.查询 data stream
curl -X GET "http://localhost:9200/_data_stream?pretty"
```