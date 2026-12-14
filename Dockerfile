# ---- DriveX static website ----
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="dommy-web" \
      org.opencontainers.image.description="DriveX car rental static website served by Nginx"

# Remove default site and add our config
RUN rm -rf /usr/share/nginx/html/*
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Copy website files (see .dockerignore for what is excluded)
COPY . /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
