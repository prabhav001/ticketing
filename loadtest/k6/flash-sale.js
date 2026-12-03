// Flash-sale scenario (Phase 9). Run: k6 run loadtest/k6/flash-sale.js
// Each VU will: join waiting room -> get admission -> hold seats -> order -> pay.
// Until those endpoints exist, this ramps traffic against the readiness probe.
import http from "k6/http";
import { check } from "k6";

const BASE_URL = __ENV.BASE_URL || "http://localhost:8080";

// 409 (seat taken) and 429 (rate limited) are expected outcomes, not failures.
http.setResponseCallback(http.expectedStatuses({ min: 200, max: 299 }, 409, 429));

export const options = {
  scenarios: {
    flash_sale: {
      executor: "ramping-arrival-rate",
      startRate: 0,
      timeUnit: "1s",
      preAllocatedVUs: 200,
      stages: [
        { target: 200, duration: "30s" },
        { target: 200, duration: "1m" },
      ],
    },
  },
  thresholds: {
    http_req_failed: ["rate<0.001"],
  },
};

export default function () {
  const res = http.get(`${BASE_URL}/actuator/health/readiness`);
  check(res, { "ready": (r) => r.status === 200 });
}
