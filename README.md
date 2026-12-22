# 🎬 RegalCinema Frontend

Web application for **RegalCinema — Vintage Singleplex**, built with **React**, **Vite**, and **Tailwind CSS**, and served via **Nginx** in production.

## ✨ Features

- 🎭 Vintage singleplex UI with maroon-and-gold theme
- 🍿 Movie & showtime browsing backed by `catalog-service`
- 💺 Interactive 150-seat auditorium map with real-time 7-minute seat locking (`booking-service`)
- 💳 Integrated Regal Wallet top-up and one-tap ticket checkout (`wallet-service`)
- 🎟️ Gate pass QR code ticket view & cancellation support (`qrcode.react`)

## ⚙️ Build-Time / Environment Configuration

| Variable | Description | Default |
| :--- | :--- | :--- |
| `VITE_AUTH_API` | Auth service base URL | `https://regalcinema-auth.devopsinsiders.com` |
| `VITE_CATALOG_API` | Catalog service base URL | `https://regalcinema-catalog.devopsinsiders.com` |
| `VITE_WALLET_API` | Wallet service base URL | `https://regalcinema-wallet.devopsinsiders.com` |
| `VITE_BOOKING_API` | Booking service base URL | `https://regalcinema-booking.devopsinsiders.com` |

## 🚀 Running Locally & with Docker

### 🐳 Docker (Nginx)
```bash
docker build \
  --build-arg VITE_AUTH_API="https://regalcinema-auth.devopsinsiders.com" \
  --build-arg VITE_CATALOG_API="https://regalcinema-catalog.devopsinsiders.com" \
  --build-arg VITE_WALLET_API="https://regalcinema-wallet.devopsinsiders.com" \
  --build-arg VITE_BOOKING_API="https://regalcinema-booking.devopsinsiders.com" \
  -t regalcinema-frontend .
docker run -p 8080:80 regalcinema-frontend
```

### 💻 Local Development
```bash
npm install
npm run dev
```

## Roll back Dev

Find the previous healthy image digest in the Deploy Dev job log. Set the
GitHub `dev` environment variable `DEV_ROLLBACK_REQUEST` to
`<RUN_ID>:sha256:<DIGEST>`, where `RUN_ID` is the number in the URL of
the Deploy Dev run you want to rerun. Re-run that job in GitHub Actions. The
workflow pulls and health-checks the specified image without rebuilding it.

Clear the variable once the rollback completes. The request only applies to
retries of the named run, so new commits to `develop` deploy normally.
