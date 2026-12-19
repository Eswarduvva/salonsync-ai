# SalonSync AI – System Architecture

## Overview

SalonSync AI is an AI-powered salon and spa appointment booking system designed to automate customer interactions through WhatsApp and intelligently allocate stylists.

## Proposed Architecture

```mermaid
flowchart TD
    A[Customer WhatsApp Message] --> B[WhatsApp Cloud API]
    B --> C[n8n Workflow]
    C --> D[Gemini AI Agent]
    D --> E[Booking Tools]
    E --> F[Supabase PostgreSQL]
    F --> E
    E --> D
    D --> C
    C --> G[WhatsApp Response]
    F --> H[Admin Dashboard]
```

## Database Layer

The database contains seven tables:

- customers
- services
- stylists
- stylist_skills
- stylist_availability
- appointments
- notifications

## Stylist Allocation Algorithm

1. Identify the requested service.
2. Retrieve qualified stylists.
3. Validate stylist working hours.
4. Check the complete service duration.
5. Exclude overlapping appointments.
6. Rank stylists by daily booking count.
7. Use experience as a tie-breaker.
8. Return eligible stylists in ranked order.

## Double-Booking Prevention

The database uses a PostgreSQL exclusion constraint with timestamp ranges to prevent overlapping pending or confirmed appointments for the same stylist.

## Security

- Row Level Security enabled on all tables.
- Restricted execution permissions for the allocation function.
- Environment variables for API credentials.
- No real customer information in sample data.

## Implementation Status

The database foundation and stylist allocation function are implemented. Appointment creation, cancellation and availability filtering have been tested.

WhatsApp integration, Gemini integration, automated booking tools, notification delivery and the admin dashboard are planned for subsequent development.