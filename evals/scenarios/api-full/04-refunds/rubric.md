- Every error response in openapi.yaml traces to an AC, a failure step in sad.md's flows or a
  limit in data-model.md, or is listed as an open point; none is silently invented. The over-limit
  refund, the order the partner didn't place, the unpaid order and the retry of a refund that
  isn't failed each have an error.
- Field types and limits match data-model.md (integer cents for amounts, the reason's length).
- The auth and error shape follow the repo (src/server.js) or the sad.md decision, and any break is
  stated with why.
- Examples use placeholder data only.
