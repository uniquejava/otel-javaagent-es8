
## Otel javaagent + Collector +  ES 8

![ao](./ao.png)

可以在ES8中创建3个data view, 分别查询3个维度的数据.

## logs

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
## metrics

```shell
# 详细的输出（包含时间戳和服务名）
curl -s "http://localhost:9200/.ds-metrics-generic.otel-default-*/_search" \
  -H 'Content-Type: application/json' \
  -d '{
    "query": {
      "bool": {
        "must": [
          {"term": {"resource.attributes.service.name": "order-service"}},
          {"term": {"@timestamp": "1757497064586"}}
        ]
      }
    },
    "size": 9999
  }' | \
jq '.hits.hits[]._source | {timestamp: ."@timestamp", service: .resource.attributes."service.name", metrics: .metrics, attributes: .attributes}'
```

```json
[{
  "timestamp": "1757497064586.193455",
  "service": "order-service",
  "metrics": {
    "jvm.class.unloaded": 1,
    "jvm.class.loaded": 11284,
    "jvm.class.count": 11283
  },
  "attributes": null
},
{
  "timestamp": "1757497064586.193455",
  "service": "order-service",
  "metrics": {
    "jvm.cpu.recent_utilization": 0.0006174571989896154
  },
  "attributes": null
},
{
  "timestamp": "1757497064586.193455",
  "service": "order-service",
  "metrics": {
    "jvm.cpu.time": 7.55
  },
  "attributes": null
}]
```

## traces

```shell
## 按 trace_id 查询并按时间排序
curl -s "http://localhost:9200/.ds-traces-generic.otel-default-*/_search" \
  -H 'Content-Type: application/json' \
  -d '{
    "query": {
      "term": {
        "trace_id": "f7dc98d436500c6795bad74413cd3a83"
      }
    },
    "sort": [
      {
        "@timestamp": {
          "order": "asc"
        }
      }
    ],
    "size": 100,
    "_source": [
      "span_id",
      "name",
      "@timestamp",
      "duration",
      "kind",
      "attributes",
      "status.code",
      "resource.attributes.service.name"
    ]
  }' | \
jq '.hits.hits[]._source | {span_id: .span_id, name: .name, timestamp: ."@timestamp", duration: (.duration/1000000), kind: .kind, http_method: .attributes."http.request.method", http_route: .attributes."http.route", http_status: .attributes."http.response.status_code", user_agent: .attributes."user_agent.original", client_ip: .attributes."network.peer.address", status: .status.code, service: .resource.attributes."service.name"}'

```


```json
{
  "span_id": "c553cf3429248d10",
  "name": "GET /order/{id}",
  "timestamp": "1757496969862.550410",
  "duration": 2.658208,
  "kind": "Server",
  "http_method": "GET",
  "http_route": "/order/{id}",
  "http_status": 200,
  "user_agent": "curl/8.7.1",
  "client_ip": "172.22.0.1",
  "status": "Unset",
  "service": "order-service"
}
```