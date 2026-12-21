# API Authentication Guide

This guide documents the JWT authentication flow, token lifecycle, and error handling for StellarSend Backend API consumers.

## Overview

StellarSend uses **HS256-signed JSON Web Tokens (JWT)** for authenticating protected API routes (`src/middleware/auth.rs`).

- **Configuration (`src/config.rs`):**
  - `JWT_SECRET`: Required signing secret (minimum 32 characters).
  - `JWT_EXPIRY_HOURS`: Token lifetime in hours (configured per environment).

## Authentication Flow

### 1. Register (`POST /api/auth/register`)

Creates a new user account and returns a signed JWT along with the user profile (`src/routes/auth.rs`):

- **Validations:**
  - `email`: Non-empty, trimmed, lowercased, must contain `@` (uniqueness enforced; duplicate returns `AppError::Conflict`).
  - `password`: Minimum 8 characters (hashed with `bcrypt` using `DEFAULT_COST`).
  - `full_name`: Required, non-empty.
- **Response (`200 OK`):**
  ```json
  {
    "success": true,
    "data": {
      "token": "<jwt>",
      "user": { "id": "...", "email": "...", "full_name": "..." }
    }
  }
  ```

### 2. Login (`POST /api/auth/login`)

Authenticates an active user (`is_active = TRUE`) by email and password, returning `{ "success": true, "data": { "token": "...", "user": ... } }`. Invalid credentials return `AppError::InvalidCredentials`.

### 3. Calling Protected Routes

Include the JWT in the `Authorization` HTTP header using the `Bearer` scheme:

```http
Authorization: Bearer <jwt>
```

On protected endpoints, the `AuthUser` extractor (`FromRequestParts`) validates:
1. Presence of the `Authorization` header (`AppError::Unauthorized` if missing).
2. `Bearer <token>` prefix (`AppError::Unauthorized` if malformed).
3. HS256 signature and `exp` timestamp via `decode_jwt()` (`AppError::TokenExpired` if expired, `AppError::InvalidToken` if invalid).
4. Valid UUID in `claims.sub` (`AppError::InvalidToken` if invalid).

## Token Claims & Refresh Behavior

Each issued token contains (`JwtClaims`):
- `sub`: User UUID string
- `email`: User email
- `iat`: Issued-at Unix timestamp (UTC)
- `exp`: Expiration Unix timestamp (`iat + JWT_EXPIRY_HOURS`)

There is currently no separate `/api/auth/refresh` endpoint; when a token expires (`TokenExpired`), clients should re-authenticate via `POST /api/auth/login` to obtain a fresh JWT.

## Error Handling

| Error Variant | Trigger | Recommended Client Action |
|---|---|---|
| `Unauthorized` | Missing header or missing `Bearer ` prefix | Prompt user to sign in |
| `TokenExpired` | JWT `exp` claim is in the past | Clear stored token and re-authenticate via `/api/auth/login` |
| `InvalidToken` | Bad signature, malformed JWT, or invalid `sub` UUID | Clear stored token and re-authenticate |
| `InvalidCredentials` | Wrong email/password or inactive account | Show invalid credentials message |
| `Conflict` | Email already registered on `/api/auth/register` | Prompt user to log in instead |
| `Validation` | Invalid email, password `< 8` chars, or empty `full_name` | Display validation feedback |
