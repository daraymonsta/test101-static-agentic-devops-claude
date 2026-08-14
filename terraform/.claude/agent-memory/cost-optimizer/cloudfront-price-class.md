---
name: cloudfront-price-class-opportunity
description: Portfolio site using PriceClass_200; PriceClass_100 would save 20-30% for low-traffic personal site
metadata:
  type: project
---

**Fact**: Current CloudFront distribution configured with PriceClass_200, which includes more edge locations globally.

**Why**: PriceClass_200 adds edge locations beyond North America and Europe (which PriceClass_100 covers). For a personal portfolio with low global traffic, paying for far-edge access is unnecessary waste.

**How to apply**: For traffic-light personal/portfolio sites, recommend PriceClass_100 unless user confirms global audience or CDN performance data shows value in extra locations. Save ~$1-3/month per 100k requests (typical low-traffic site).

**Context**: This is a static portfolio site (index.html, style.css, images), not production-scale. Estimated savings 20-30% on CloudFront egress costs.
