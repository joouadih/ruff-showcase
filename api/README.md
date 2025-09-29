# [Showcase] - RUFF - API 🐶🗄️

The Ruff backend is powered by **Node.js** and provides a robust REST API for managing users, dogs, kennels, and matchmaking.

🐶 The overview is described at [Dog Matchmaking ](../README.md) 🐶

---

## ⚡ Features & Setup

- **User authentication** using JSON Web Tokens (JWT)
- **Database**: MongoDB for storing users, dogs, kennels, and sessions
- **REST API routing** with Express
- **Image uploads**: Stored locally in the `public/` folder (not recommended for production)
- **Geo-location**: GeoHash encoding for GPS location queries
- **Mock data**: Seeded into the database on server startup for easy testing (`db/mock.ts`)
- **Middlewares**:
  - Enforces JSON request format
  - Verifies JWT for protected routes
- **Prettier Formatting**: Ensures consistent code style.
- **TypeScript → CommonJS (ES2020)**
- **Strict TypeScript**
- **Jest Testing Enabled**

---

## 🛠️ Middleware

1. **JSON format enforcement**  
   Ensures that all API requests use `application/json` content type.

2. **JWT verification**  
   Protects routes and validates authentication tokens to secure sensitive endpoints.

---

## 🗂️ Mock Data

On server startup, the API seeds the database with mock data for users, dogs, and kennels to simplify development and testing. Check the file `db/mock.ts` for details of the mock dataset.

---

## 🚀 Deployment & Virtualization

- **Docker**: Containerizes the API for consistent development and production environments. Check the folder `/docker` for details.

---

## ⚠️ Notes

- Storing images locally is **for development purposes only**. In production, consider cloud storage options such as AWS S3 or Firebase Storage.
- This API is designed to integrate seamlessly with the Flutter frontend, but currently lacks a verification to ensure that the client has actually run the inference model correctly.

---

This Node.js API forms the backbone of Ruff’s matchmaking platform, handling data, authentication, and location-based features while remaining lightweight and scalable.
