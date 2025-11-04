# Build stage
FROM golang:1.23-alpine AS builder

# Set working directory
WORKDIR /app

# Copy all source code (including go.mod, go.sum)
COPY . .

# Build the application (Go will download modules as needed)
# Using vendor mode to avoid module downloads if vendor exists
RUN CGO_ENABLED=0 GOOS=linux go build -mod=mod -o /app/server ./cmd/server

# Runtime stage
FROM alpine:latest

WORKDIR /root/

# Copy the binary from builder
COPY --from=builder /app/server .

# Copy static files for Swagger UI
COPY --from=builder /app/static ./static

# Expose port
EXPOSE 8080

# Set environment variables (can be overridden)
ENV PORT=8080
ENV DATABASE_URL=postgres://postgres:bugude@localhost:5432/postgres?sslmode=disable

# Run the application
CMD ["./server"]
