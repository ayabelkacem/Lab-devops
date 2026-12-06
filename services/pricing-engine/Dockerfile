FROM golang:1.22-alpine AS build
WORKDIR /src
COPY go.mod .
COPY main.go .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /pricing-engine .

FROM alpine:3.20
RUN apk --no-cache add ca-certificates
COPY --from=build /pricing-engine /pricing-engine
EXPOSE 8080
ENTRYPOINT ["/pricing-engine"]
