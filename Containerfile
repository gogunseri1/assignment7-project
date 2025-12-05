# Use the latest Fedora image
FROM fedora:latest

# Update and install necessary packages
RUN dnf -y update && \
    dnf -y install httpd shadow-utils && \
    dnf clean all

# Create the required groups and users, checking if they already exist
RUN getent group sync || groupadd sync && \
    getent group nobody || groupadd nobody && \
    getent passwd sync || useradd -m sync && \
    getent passwd collin || useradd -m collin && \
    getent passwd nobody || useradd -r -s /sbin/nologin nobody

# Create the /structure directory as root with permissions 777
RUN mkdir -p /structure && \
    chmod 777 /structure && \
    chown root:root /structure

# Create /structure/sync-work and /structure/nobody-work directories
# with appropriate user ownership
RUN mkdir -p /structure/sync-work && \
    mkdir -p /structure/nobody-work && \
    chown sync:sync /structure/sync-work && \
    chown nobody:nobody /structure/nobody-work

# Install and configure Apache (httpd)
RUN dnf install -y httpd && \
    dnf clean all

# Fix AH00558 warning
RUN echo "ServerName localhost" >> /etc/httpd/conf/httpd.conf

# Create the /var/www/html/index.html file with the required content
RUN echo "Containers are easy!" > /var/www/html/index.html

# Expose port 80 for HTTP service
EXPOSE 80

# Set Apache to run in the foreground when the container starts
ENTRYPOINT ["/usr/sbin/httpd", "-DFOREGROUND"]