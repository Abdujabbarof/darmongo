FROM golang:1.24-alpine AS build
WORKDIR /src
COPY . .
# go.sum birinchi build’da yaratiladi (internet kerak)
RUN go mod tidy && CGO_ENABLED=0 go build -o /out/api ./cmd/api

FROM alpine:3.20
RUN apk add --no-cache ca-certificates tzdata
ENV TZ=Asia/Tashkent
WORKDIR /app
COPY --from=build /out/api /app/api
EXPOSE 8080
CMD ["/app/api"]
