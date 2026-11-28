# STRP_Admin V1.0

![Lua](https://img.shields.io/badge/Lua-Backend-000080) ![JavaScript](https://img.shields.io/badge/JavaScript-NUI-F7DF1E) ![RedM](https://img.shields.io/badge/Platform-RedM-red) ![Status](https://img.shields.io/badge/Version-1.0-blue) ![Licence](https://img.shields.io/badge/Licence-Proprietary-lightgrey)

## Overview

STRP_Admin is a custom full-stack administration and moderation resource developed for South Tahoma, a RedM roleplay community. It centralises staff operations, player administration, disciplinary records and player support in a single in-game interface, backed by an event-driven Lua server and relational database integration.

The project demonstrates practical multiplayer systems engineering, role-based access control, state management, external service integration and custom web interface development.

## Features

| Module | Capabilities |
|---|---|
| Player administration | Online player registry, character lookup, online/offline statistics, employment, inventory and currency management |
| Staff administration | Discord-derived rank hierarchy, configurable command permissions, staff duty status, staff chat and announcements |
| Support tickets | Creation, claiming, replies, release, closure, disconnect handling, live notifications and daily resolution counters |
| Discipline | Timed bans, warnings, removal of sanctions, historical records, configurable warning-triggered auto-bans and connection-time ban checks |
| Character management | Character deletion, archival on character kill, restoration and confirmation workflows |
| In-game utilities | Healing, revival, teleportation, freezing, spectating, noclip, god mode and map tracking components |
| Session tracking | Player lifecycle events, playtime heartbeats, elapsed-time validation and database saves on disconnect |
| External integration | Discord role retrieval, structured webhook logs and bot notification for expired bans |

Some command paths and integrations require further end-to-end verification; the existence of a handler does not establish that every command works in every deployment.

## Administration interface

The custom NUI uses HTML, CSS and vanilla JavaScript without a frontend framework. Features include searchable player and ticket lists, a player detail pane, permission-aware action controls, online staff indicators, ticket counters, conversation threads and toast notifications outside the main panel.

A reusable Promise-based modal system supports confirmation dialogs, text and numeric input, dropdowns, multi-field forms and searchable image grids for selecting game items and weapons. The interface uses a shared state object, data normalisation and HTML escaping for rendered text. CSS custom properties, Flexbox and Grid provide a consistent dark navy and gold design.

## Architecture

```mermaid
flowchart TD
    U[In-game NUI: HTML CSS JavaScript] <-->|NUI callbacks and messages| C[Client Lua: commands and game natives]
    C <-->|Network events| S[Server Lua: controllers]
    S --> P[Admin permission checks]
    S --> M[Player, Admin, Ticket and Blip objects]
    M --> D[(MySQL-compatible database via oxmysql)]
    S --> V[VORP Core and Inventory]
    P --> R[Discord role integration]
    S --> W[Discord webhooks and bot endpoint]
```

### Server-side design

- Object-oriented Lua using metatables, constructors and instance methods.
- In-memory registries for player, staff, ticket and blip objects.
- Centralised `Admin.Require()` and rank-based permission evaluation.
- Event controllers separated by administrative responsibility.
- Parameterised SQL queries, callback-based and awaited database operations, and transactions for character deletion.
- JSON serialisation for disciplinary records and structured data exchange.
- Lifecycle handlers for player connection, character selection, disconnection and resource restart.

### Client-side design

Client Lua translates chat commands and NUI callbacks into network events, and handles native game operations. Server responses update the NUI using structured messages. Administrative permission checks belong on the server; interface visibility is a usability feature rather than a security boundary.

### Frontend modules

| File | Responsibility |
|---|---|
| `admin-ui-state.js` | Shared state, constants and permission mappings |
| `admin-ui-helpers.js` | Normalisation, validation, escaping and NUI transport |
| `admin-ui-modal.js` | Reusable asynchronous modal and form system |
| `admin-ui-render.js` | Dynamic player, staff and ticket rendering |
| `admin-ui-actions.js` | User interaction and administrative action workflows |
| `admin-ui-events.js` | Event listeners, server updates and notifications |
| `admin-ui-main.js` | DOM registration and initialisation |

## Support ticket lifecycle

```mermaid
stateDiagram-v2
    [*] --> Pending: Player submits report
    Pending --> Accepted: Staff claims
    Accepted --> Pending: Staff releases
    Pending --> Disconnected: Player disconnects
    Accepted --> Disconnected: Player disconnects
    Disconnected --> Pending: Reconnection handling
    Disconnected --> Accepted: Staff claims
    Accepted --> Closed: Staff resolves
    Disconnected --> Closed: Staff closes
    Closed --> [*]
```

Tickets are maintained in memory in the supplied implementation. Reconnection handling exists, but identity matching across changed session IDs requires validation. Ticket state and daily counters are not guaranteed to survive resource restarts.

## Technology stack

| Technology | Purpose |
|---|---|
| Lua | Server logic, client scripts and game integration |
| JavaScript (ES6+) | NUI application logic |
| HTML5 / CSS3 | Custom in-game interface |
| RedM / Cfx.re | Multiplayer runtime and NUI bridge |
| VORP Core / Inventory | Character and inventory integration |
| oxmysql | SQL database access |
| k-discord-int | Discord role integration |
| Discord webhooks / HTTP JSON | Moderation logging and bot notifications |

## Database integration

The source references the `strp_admin`, `characters`, `bank_users`, `history_characters` and `visn_telegram_characters` tables. It stores account-level moderation data, character playtime and historical character records. Existing VORP and server-specific tables are dependencies; the complete schema and constraints are not documented here.

## Installation and configuration

This repository is a portfolio/source reference, not a verified standalone release. Deployment requires a compatible RedM server, VORP resources, oxmysql, Discord integration and the original resource manifest and database schema. Configure resource load order, `Config.permissions`, `Config.adminRoles`, donor/tester roles, locations, warning policies and private integration credentials before testing. Keep server-only credentials out of shared/client scripts. Once the manifest and dependencies are configured, the resource would normally be started with `ensure strp_admin` (adjust to the actual resource folder name).

## Usage

Common command examples (actual names are configurable):

- `/amenu` — open the administration panel.
- `/report <reason>` — submit a support ticket.
- `/tickets` or `/reports` — open the ticket view.
- `/ar <ticketId>` — claim a ticket (verify alias configuration).
- `/mytime` — view recorded playtime.

## Engineering priorities

- Validate server-side inputs and enforce permission checks on every privileged network event.
- Keep private credentials and player identifiers out of public repositories and screenshots.
- Verify command-to-event mappings and configuration compatibility.
- Improve durable ticket storage, role refresh, transactional restoration and automated regression testing.

## About the developer

Developed as part of four years of lead development experience within the South Tahoma RedM ecosystem. The project showcases full-stack development, technical ownership, multiplayer infrastructure integration and operational problem-solving.

## Licence

Proprietary software. All rights reserved by the applicable copyright holders. Public source visibility does not grant general permission to modify, redistribute or commercially exploit the code. See `LICENSE` for applicable terms. Third-party dependencies retain their respective licences.
