import http from "k6/http";
import { check } from "k6";

const baseUrl = __ENV.BASE_URL || "http://order-api.perf-lab.svc.cluster.local";

export const options = {
  scenarios: {
    saturation: {
      executor: "ramping-arrival-rate",
      startRate: 25,
      timeUnit: "1s",
      preAllocatedVUs: 200,
      maxVUs: 500,
      stages: [
        { target: 25, duration: "1m" },
        { target: 50, duration: "1m" },
        { target: 75, duration: "1m" },
        { target: 100, duration: "1m" },
        { target: 125, duration: "1m" },
        { target: 150, duration: "2m" },
      ],
    },
  },
};

export default function () {
  const response = http.post(
    `${baseUrl}/order`,
    JSON.stringify({ id: `order-${__ITER}`, quantity: 1 }),
    {
      headers: { "Content-Type": "application/json" },
      timeout: "35s",
    }
  );
  check(response, { "request completed": (r) => r.status > 0 });
}
