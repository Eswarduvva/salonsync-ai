# SalonSync AI

### Salon & Spa WhatsApp Booking with Intelligent Stylist Allocation

An AI-powered appointment management system designed to automate salon and spa bookings through WhatsApp using intelligent stylist allocation and workflow automation.

## Problem Statement

Traditional salon appointment management involves manual communication, scheduling conflicts, delayed responses and inefficient stylist allocation.

SalonSync AI aims to solve these problems by combining conversational AI with reliable database-driven booking logic.

## Features

### Implemented

- PostgreSQL relational database
- Salon service and pricing management
- Stylist skill mapping
- Stylist working schedules
- Availability checking
- Workload-based stylist ranking
- Experience-based ranking
- Database-level double-booking protection
- Appointment creation and cancellation through SQL
- Row Level Security

### Planned

- WhatsApp booking assistant
- Gemini LLM integration
- n8n workflow automation
- Automated appointment booking and rescheduling
- Customer stylist preferences
- Appointment confirmations and reminders
- Salon administration dashboard

## Technology Stack

| Technology | Purpose | Status |
|---|---|---|
| Supabase | Database platform | Implemented |
| PostgreSQL | Database and booking logic | Implemented |
| SQL | Stylist allocation and testing | Implemented |
| GitHub | Version control | Implemented |
| n8n | Workflow automation | Planned |
| Gemini | Conversational AI | Planned |
| WhatsApp Cloud API | Customer communication | Planned |
| Lovable | Admin dashboard | Planned |

## Project Architecture

```mermaid
flowchart TD
    A[WhatsApp Customer] --> B[n8n]
    B --> C[Gemini AI Agent]
    C --> D[Booking Tools]
    D --> E[Supabase Database]
    E --> D
    D --> C
    C --> B
    B --> F[Customer Response]
```

The architecture represents the intended end-to-end system. The database layer is the current implementation.

## Repository Structure

```
salonsync-ai/
├── database/
│   ├── schema.sql
│   ├── seed_data.sql
│   ├── stylist_allocation.sql
│   └── test_queries.sql
├── docs/
│   └── architecture.md
├── .env.example
├── .gitignore
└── README.md
```

## Database Setup

1. Create a new Supabase project.
2. Open the SQL Editor.
3. Execute `database/schema.sql`.
4. Execute `database/seed_data.sql`.
5. Execute `database/stylist_allocation.sql`.
6. Run `database/test_queries.sql` to verify functionality.

Run setup scripts once against a fresh development database. Sample working schedules cover 30 days from the seed execution date.

## Stylist Allocation Logic

The allocation function filters stylists based on service expertise, working hours, service duration and existing appointments.

Eligible stylists are ranked by:

1. Lowest daily appointment count.
2. Highest experience.
3. Stylist ID as a deterministic tie-breaker.

## Sample Data

| Entity | Records |
|---|---:|
| Database tables | 7 |
| Salon services | 8 |
| Stylists | 5 |
| Stylist skill mappings | 16 |
| Availability records | 150 |
| Test customers | 3 |

## Example Test Result

For a facial appointment at 2 PM, the system initially returned:

| Stylist | Experience | Daily bookings |
|---|---:|---:|
| Divya | 7 years | 0 |
| Sneha | 6 years | 0 |
| Anjali | 4 years | 0 |

After Divya was booked, the availability function returned only Sneha and Anjali. After cancellation, Divya became available again.

## Week 1 Progress

- Completed database design and implementation.
- Populated the database with fictional salon data.
- Developed the stylist allocation function.
- Tested appointment creation.
- Verified overlapping appointment filtering.
- Verified cancellation and availability restoration.
- Implemented database-level double-booking protection.

## Next Steps

- Integrate WhatsApp Cloud API.
- Develop n8n workflows.
- Integrate Gemini for intent recognition.
- Implement secure and atomic booking operations.
- Configure application access policies.
- Implement customer notifications.
- Develop the salon administration dashboard.

## Author

**Duvva Eswar Sai Krishna**

AI Agent Internship Project

GitHub: https://github.com/Eswarduvva

## Project Status

Week 1 – Database foundation and stylist allocation implemented. End-to-end AI agent integration is in development.