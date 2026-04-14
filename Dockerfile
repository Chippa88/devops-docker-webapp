# ============================================================
# DOCKERFILE — DevOps Home Lab Project #2
# Author: Chip Sineath
# ============================================================
# WHAT IS A DOCKERFILE?
#   A Dockerfile is a recipe for building a Docker container image.
#   Think of it like a shopping list + cooking instructions for
#   a complete, self-contained environment for your app.
#
#   When you run 'docker build', Docker reads this file top to bottom
#   and executes each instruction, creating a "snapshot" (image) of
#   your app + everything it needs to run.
#
#   When you run 'docker run', Docker starts a container FROM that
#   image — a running instance of your snapshot.
# ============================================================

# FROM: Every Dockerfile starts with a base image.
# This is like saying "start with a fresh Ubuntu Linux installation
# that already has nginx (a web server) installed and configured."
# The : specifies the version tag. 'alpine' = a tiny Linux variant
# (only ~5MB!) — perfect for containers because smaller = faster.
FROM nginx:alpine

# LABEL: Metadata about this image. Not required, but good practice.
# These labels help other people (and tools) understand what this image is.
LABEL maintainer="Chip Sineath <chip.sineath92@gmail.com>"
LABEL description="DevOps Home Lab - Project 2: Dockerized Web App"
LABEL version="1.0"

# WORKDIR: Sets the working directory INSIDE the container.
# All subsequent commands run from this directory.
# If the directory doesn't exist, Docker creates it.
# This is like 'cd /usr/share/nginx/html' in Linux.
WORKDIR /usr/share/nginx/html

# RUN: Executes a command during the IMAGE BUILD step.
# This is how you install software or configure things.
# We're removing nginx's default welcome page so our app
# is the only thing that shows up.
RUN rm -rf ./*

# COPY: Copies files from your LOCAL machine INTO the container image.
# Format: COPY <source on your computer> <destination in container>
# The dot (.) means "current directory in the container" (which is
# /usr/share/nginx/html because of our WORKDIR above)
COPY ./app/ .

# COPY the nginx configuration file
# This tells nginx HOW to serve our app (which port, which directory, etc.)
COPY ./nginx.conf /etc/nginx/conf.d/default.conf

# EXPOSE: Documents which port this container listens on.
# This doesn't actually OPEN the port — it's documentation.
# The actual port mapping happens when you run 'docker run -p 8080:80'
# which maps port 8080 on your machine to port 80 inside the container.
EXPOSE 80

# HEALTHCHECK: Docker will run this command periodically to verify
# the container is actually working, not just running.
# --interval=30s: check every 30 seconds
# --timeout=3s: if no response in 3 seconds, it's considered failed
# --retries=3: fail 3 times before marking container as "unhealthy"
# curl: makes an HTTP request to localhost (inside the container)
# The -f flag makes curl return an error code if the server returns
# an HTTP error (like 404 or 500), not just network errors.
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

# CMD: The command that runs when the container STARTS.
# This is different from RUN — RUN happens at build time, CMD at runtime.
# For nginx:alpine, this starts the nginx web server in the foreground.
# "daemon off" means nginx stays in the foreground (important for Docker —
# if the main process exits, the container stops)
CMD ["nginx", "-g", "daemon off;"]
