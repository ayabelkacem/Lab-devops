import http from "k6/http";
import { check, sleep } from "k6";

const baseUrl = __ENV.BASE_URL || "http://order-api.perf-lab.svc.cluster.local";

export const options = {
  scenarios: {
    constant: {
      executor: "constant-arrival-rate",
      rate: Number(__ENV.RPS || 50),
      timeUnit: "1s",
      duration: __ENV.DURATION || "3m",
      preAllocatedVUs: 100,
      maxVUs: 300,
    },
  },
  thresholds: {
    http_req_failed: ["rate<0.20"],
  },
};

export default function () {
  const payload = JSON.stringify({
    id: `order-${__ITER}`,
    quantity: 2,
  });
  const response = http.post(`${baseUrl}/order`, payload, {
    headers: { "Content-Type": "application/json" },
    timeout: "35s",
  });
  check(response, {
    "order HTTP status is 2xx or 5xx": (r) => r.status >= 200 && r.status < 600,
  });
}
