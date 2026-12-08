+++
date = '2026-07-20T01:52:33+05:30'
title = 'Patient Billing System'
description = 'Insurance claims, asynchronous AI agents and a Django backend.'

+++

A Zango/Django app for managing insurance-claim billing: intake and tracking claims through a full lifecycle (draft → submitted → under review → approved/denied → appealed → closed), with role-based permissions for billing staff and managers at each step. A set of AI agents (claim validator, denial analyzer, appeal drafter) runs as independent Celery tasks to help process claims and draft appeals on denials. Background jobs run through Celery and Redis; data is stored in PostgreSQL. The denial analyzer and appeal drafter run independently, so neither has to wait for the other.

I deployed it to AWS Lightsail behind Caddy with Let's Encrypt TLS, and fixed a debug-mode information leak and a CSRF configuration bug along the way.

![Billing dashboard showing claim statistics and agent activity](https://raw.githubusercontent.com/shekhawatxyz/patientbilling/bfe6cf6f9ff157a59d3b8e7fdab14f6c0e5d340c/docs/screenshots/dashboard.png)

*The billing dashboard from the project repository.*

[GitHub repo](https://github.com/shekhawatxyz/patientbilling) · [Design docs](https://app.notion.com/p/parakram/Patient-Billing-System-39ecbcdf8f20819a8a63f40ff20af215?source=copy_link).
