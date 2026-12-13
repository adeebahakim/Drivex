<<<<<<< HEAD

# Use Nginx to run the static website
FROM nginx:alpine

# Set the website directory
WORKDIR /usr/share/nginx/html

# Remove the default Nginx welcome page
RUN rm -rf /usr/share/nginx/html/*

# Copy all website files into Nginx
COPY . /usr/share/nginx/html/

# Allow access on port 80
EXPOSE 80

# Start Nginx in the foreground
=======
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

>>>>>>> ad0ce668b3d8af08aa599f4c4a50e53972b9b57a
CMD ["nginx", "-g", "daemon off;"]
