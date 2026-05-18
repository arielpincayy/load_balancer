#!/bin/bash

# IDs o Nombres de tus contenedores Fedora
CLIENT1="GNS3.fedora-gns3_image-1.97a504ea-7f85-4a44-b221-fef4b34d72a0"
CLIENT2="GNS3.fedora-gns3_image-2.97a504ea-7f85-4a44-b221-fef4b34d72a0" # Ajusta el ID si es diferente

# El comando que ejecutaremos dentro de cada uno
# Hacemos 50 peticiones en cada uno para un total de 100
TEST_CMD='for i in $(seq 1 50); do curl -s --connect-timeout 2 http://192.168.100.5 | grep -o "NODO [1-2]" || echo "FALLO"; done'

echo "-------------------------------------------------------"
echo "Lanzando pruebas concurrentes en CLIENTE 1 y CLIENTE 2"
echo "-------------------------------------------------------"

# Ejecución en paralelo redireccionando a archivos temporales
docker exec -i $CLIENT1 sh -c "$TEST_CMD" > log_cliente1.txt 2>&1 &
PID1=$!

docker exec -i $CLIENT2 sh -c "$TEST_CMD" > log_cliente2.txt 2>&1 &
PID2=$!

echo "[*] Pruebas en ejecución (PIDs: $PID1, $PID2)..."

# Esperar a que ambos terminen
wait $PID1
wait $PID2

echo "-------------------------------------------------------"
echo "PRUEBAS FINALIZADAS. RESULTADOS CONSOLIDADOS:"
echo "-------------------------------------------------------"

echo "RESULTADOS CLIENTE 1 ($CLIENT1):"
sort log_cliente1.txt | uniq -c
echo ""

echo "RESULTADOS CLIENTE 2 ($CLIENT2):"
sort log_cliente2.txt | uniq -c

echo "-------------------------------------------------------"
# Limpieza de temporales
rm log_cliente1.txt log_cliente2.txt