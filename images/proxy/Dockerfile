FROM docker.io/library/nginx:1.27-alpine
ARG FILE_CONFIG=nginx.conf

COPY $FILE_CONFIG /etc/nginx/conf.d/default.conf

RUN sed -i 's/\r$//' /etc/nginx/conf.d/default.conf

ARG SERVER_NAME=localhost
ARG WEB_PORT=8080
RUN sed -i "s#{{ SERVER_NAME }}#${SERVER_NAME}#g" /etc/nginx/conf.d/default.conf \
    && sed -i "s#{{ WEB_PORT }}#${WEB_PORT}#g" /etc/nginx/conf.d/default.conf
