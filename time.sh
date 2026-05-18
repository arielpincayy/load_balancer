#!/bin/bash

# IDs o nombres de contenedores
CLIENT1="GNS3.fedora-gns3_image-1.97a504ea-7f85-4a44-b221-fef4b34d72a0"
CLIENT2="GNS3.fedora-gns3_image-2.97a504ea-7f85-4a44-b221-fef4b34d72a0"

URL="http://192.168.100.5"
REQUESTS=50

# Comando ejecutado dentro de cada contenedor
TEST_CMD='
for i in $(seq 1 '"$REQUESTS"'); do

    RESPONSE=$(curl -s --connect-timeout 2 '"$URL"')

    TIME=$(curl -o /dev/null -s \
        --connect-timeout 2 \
        -w "%{time_total}" \
        '"$URL"')

    NODE=$(echo "$RESPONSE" | grep -o "NODO [1-2]")

    if [ -z "$NODE" ]; then
        NODE="FALLO"
    fi

    echo "$NODE | ${TIME}s"

done
'

echo "-------------------------------------------------------"
echo "Lanzando pruebas concurrentes"
echo "-------------------------------------------------------"

# Ejecutar concurrentemente
docker exec -i $CLIENT1 sh -c "$TEST_CMD" > log_cliente1.txt 2>&1 &
PID1=$!

docker exec -i $CLIENT2 sh -c "$TEST_CMD" > log_cliente2.txt 2>&1 &
PID2=$!

echo "[*] Ejecutando pruebas..."
echo "    PID1=$PID1"
echo "    PID2=$PID2"

# Esperar a que terminen
wait $PID1
wait $PID2

echo ""
echo "-------------------------------------------------------"
echo "RESULTADOS DETALLADOS"
echo "-------------------------------------------------------"

echo ""
echo "CLIENTE 1:"
cat log_cliente1.txt

echo ""
echo "Resumen CLIENTE 1:"
cut -d "|" -f1 log_cliente1.txt | sort | uniq -c

AVG1=$(awk -F'|' '
{
    gsub(/s/, "", $2)
    sum += $2
}
END {
    print sum/NR
}' log_cliente1.txt)

echo "Tiempo promedio CLIENTE 1: ${AVG1}s"

echo ""
echo "-------------------------------------------------------"

echo ""
echo "CLIENTE 2:"
cat log_cliente2.txt

echo ""
echo "Resumen CLIENTE 2:"
cut -d "|" -f1 log_cliente2.txt | sort | uniq -c

AVG2=$(awk -F'|' '
{
    gsub(/s/, "", $2)
    sum += $2
}
END {
    print sum/NR
}' log_cliente2.txt)

echo "Tiempo promedio CLIENTE 2: ${AVG2}s"

echo ""
echo "-------------------------------------------------------"

AVG_TOTAL=$(cat log_cliente1.txt log_cliente2.txt | awk -F'|' '
{
    gsub(/s/, "", $2)
    sum += $2
}
END {
    print sum/NR
}')

echo "PROMEDIO GLOBAL: ${AVG_TOTAL}s"

echo "-------------------------------------------------------"

# Limpieza
rm -f log_cliente1.txt log_cliente2.txt