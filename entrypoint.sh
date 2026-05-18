#!/bin/sh
echo "<h1>Respuesta desde: BACKEND NODO $NODE_NAME</h1>" > /usr/share/nginx/html/index.html
# Ejecuta el comando por defecto de Nginx en primer plano
exec nginx -g "daemon off;"