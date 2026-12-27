FROM alpine:latest
RUN apk add --no-cache libc6-compat
COPY . /optic-bin
WORKDIR /optic-bin
RUN chmod +x ./optic-cplex