# Active plan — Auth, match state, and session coordination

**Status:** Planned (not implemented)  
**Goal:** Handle token expiry during active matches without coupling **auth** and **game** modules.

Related: [SECURITY_SYSTEM.md](../VPS/SECURITY_SYSTEM.md), [wfsecrets.md](../00_System_Wide/wfsecrets.md).

---

## Current state

| Piece | Status |
|-------|--------|
| Issue access + refresh JWT | Done — `POST /public/auth/dev-login` |
| Distinguish expired vs invalid access | Done — authuser guard returns `token_expired` vs `invalid_token` |
| Refresh access token | Done — `POST /public/auth/refresh` (new access only; no refresh rotation) |
| Flutter client refresh / retry | Not built |
| Match-in-progress detection | Not built |
| Match-scoped session (WS) | Phase 1 WS infra done — see [ws-system.md](ws-system.md); match credential next |

---

## Design principle: keep modules untied

| Concern | Owner | Auth imports game? |
|---------|--------|-------------------|
| JWT valid / refresh | Auth (`core/auth`, `/public/auth/*`, guards) | **No** |
| User in active match | Game (Dart WS + store) | **No** |
| When to refresh vs defer logout | App coordinator (Flutter shell) | **No** — listens to both via contracts/events |

**Auth must not** check match state before refresh. **Game must not** implement JWT refresh.

---

## Refresh during a match — always allow

Access token expiry is expected (e.g. 1 h TTL). Refresh is **non-destructive** and should run **anytime** the refresh token is valid, including mid-match.

Do **not** block refresh on the backend because a match is in progress:

- A crashed client could leave the user unable to refresh until the match ends.
- Game WebSocket traffic should not depend on a live REST access JWT on every tick.

**Client flow (REST only):**

```
GET /authuser/... → 401 token_expired
  → POST /public/auth/refresh { refresh_token }
  → store new access_token
  → retry original request
  (game WS unchanged)
```

---

## What should wait for match end

Apply **client policy** only for **destructive / session-changing** actions:

- Explicit logout
- Account switch
- Optional: leaving app / sensitive navigation (product decision)
- Later: forced revoke / admin logout

If `inMatch`, show “Finish match first?” or forfeit — **do not** block silent refresh.

---

## Architecture

```mermaid
flowchart LR
  subgraph auth_mod["auth module"]
    JWT[JWT issue / refresh / verify]
  end
  subgraph game_mod["game module"]
    MS[match lifecycle in_progress]
  end
  subgraph coord["app coordinator"]
    P[refresh silently anytime]
    L[defer logout if in_match]
  end
  JWT --> P
  MS --> L
```

### 1. Auth module (Flask + Dart HTTP)

- Stateless JWT only.
- No imports from game/match modules.
- `/public/auth/refresh` always succeeds when refresh JWT is valid.

### 2. Game module (Dart WS + persistence)

- **Source of truth** for `inMatch` / match lifecycle.
- Emits events or exposes a read-only contract to the app (not to auth):
  - e.g. `MatchSessionReader.inMatch`, `MatchStarted`, `MatchEnded`
- Optional later: `GET /service/match/status` (service tier) for internal callers — still not wired into auth refresh.

### 3. App coordinator (`flutter_base_06`)

Thin layer **above** feature modules (e.g. `lib/core/session/`):

| Event | Action |
|-------|--------|
| REST `401` + `token_expired` | Refresh immediately; retry request; no match check |
| REST `401` + `invalid_token` | Re-login (no refresh) |
| Refresh `401` | Re-login |
| User requests logout | If `inMatch` → defer or confirm forfeit; else logout |
| `MatchEnded` | Flush any queued logout / pending navigation |

Coordinator depends on **interfaces**, not concrete auth + game implementations.

---

## Longer term: match session ≠ account JWT

At match join, authenticate once with access JWT, then issue a **match-scoped credential** (WS session / room token) valid until match end.

- REST access token may expire and refresh in the background.
- Real-time play uses match session, not per-message access JWT verification.
- Match ends → drop match credential; REST uses refreshed account token.

This keeps auth at **boundaries** and game **inside** the match.

---

## Backend-only gating?

**Not recommended** for refresh: auth would need to query match state → couples modules.

If a generic hook is ever needed (e.g. admin force-logout), use an optional **core contract** only:

```
core/contracts/activity_lock_contract   # interface
modules/game/match_lock_provider         # implementation
```

Even then: **do not** use it to gate normal refresh.

---

## Implementation checklist (when scheduled)

### Phase A — Client auth (no match yet)

- [ ] Flutter token storage (secure)
- [ ] HTTP interceptor: `token_expired` → refresh → single-flight retry
- [ ] Re-login path when refresh fails

### Phase B — Match lifecycle (game)

- [ ] Match start/end state in Dart game server
- [ ] Client `MatchSessionReader` + WS events

### Phase C — Coordinator

- [ ] `SessionCoordinator` wiring auth + match reader
- [ ] Defer logout / account switch when `inMatch`
- [ ] No auth ↔ game imports

### Phase D — Match session credential (optional)

- [ ] Exchange access JWT at join for match-scoped WS token
- [ ] TTL tied to match end

### Docs / charts (same session as code)

- [ ] Update `security-auth-flow` chart + guide when client refresh ships
- [ ] Add match-session chart when Phase D starts

---

## Out of scope (this plan)

- Refresh token rotation
- Refresh token revocation / blacklist
- Google Sign-In → JWT exchange
- Backend blocking refresh based on match state
