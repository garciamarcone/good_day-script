#!/bin/bash

# =========================
# GOOD DAY - SOC SCRIPT
# Escaneo inicial de seguridad
# =========================

echo "========================================="
echo "        INICIO DE ANALISIS DEL DIA       "
echo "========================================="

FECHA=$(date +"%Y-%m-%d_%H-%M")
CARPETA="reporte_$FECHA"

mkdir -p $CARPETA

echo "[+] Carpeta de reporte creada: $CARPETA"

# =========================
# 1. IP LOCAL
# =========================
echo "[+] Obteniendo IP local..."
ip a > $CARPETA/ip_local.txt

# =========================
# 2. DISPOSITIVOS EN RED
# =========================
echo "[+] Escaneando red local..."
nmap -sn 192.168.1.0/24 > $CARPETA/dispositivos.txt

# =========================
# 3. ESCANEO DE PUERTOS
# =========================
echo "[+] Escaneo rapido de puertos..."
nmap -F 192.168.1.1 > $CARPETA/puertos_rapido.txt

echo "[+] Escaneo completo de puertos..."
nmap -p- 192.168.1.1 > $CARPETA/puertos_completo.txt

# =========================
# 4. SERVICIOS Y VERSIONES
# =========================
echo "[+] Detectando servicios y versiones..."
nmap -sV 192.168.1.1 > $CARPETA/servicios.txt

# =========================
# 5. SISTEMA OPERATIVO
# =========================
echo "[+] Detectando sistema operativo..."
nmap -O 192.168.1.1 > $CARPETA/os.txt

# =========================
# 6. PROCESOS ACTIVOS
# =========================
echo "[+] Listando procesos..."
ps aux > $CARPETA/procesos.txt

# =========================
# 7. CONEXIONES ACTIVAS
# =========================
echo "[+] Revisando conexiones activas..."
ss -tunap > $CARPETA/conexiones.txt

# =========================
# 8. USUARIOS CONECTADOS
# =========================
echo "[+] Usuarios logueados..."
who > $CARPETA/usuarios.txt

# =========================
# 9. ANALISIS BASICO (SEVERIDAD)
# =========================
echo "[+] Analizando posibles riesgos..."

grep "open" $CARPETA/puertos_completo.txt > $CARPETA/posibles_riesgos.txt

# Clasificación simple
echo "---- ALTA ----" > $CARPETA/severidad.txt
grep -E "22|21|3389" $CARPETA/posibles_riesgos.txt >> $CARPETA/severidad.txt

echo "---- MEDIA ----" >> $CARPETA/severidad.txt
grep -E "80|443" $CARPETA/posibles_riesgos.txt >> $CARPETA/severidad.txt

echo "---- BAJA ----" >> $CARPETA/severidad.txt
grep -vE "22|21|3389|80|443" $CARPETA/posibles_riesgos.txt >> $CARPETA/severidad.txt

# =========================
# 10. RESUMEN FINAL
# =========================
echo "[+] Generando resumen..."

echo "REPORTE DEL DIA: $FECHA" > $CARPETA/resumen.txt
echo "=========================" >> $CARPETA/resumen.txt
echo "" >> $CARPETA/resumen.txt

echo "Dispositivos detectados:" >> $CARPETA/resumen.txt
grep "Nmap scan report" $CARPETA/dispositivos.txt >> $CARPETA/resumen.txt

echo "" >> $CARPETA/resumen.txt
echo "Puertos abiertos:" >> $CARPETA/resumen.txt
cat $CARPETA/posibles_riesgos.txt >> $CARPETA/resumen.txt

echo "" >> $CARPETA/resumen.txt
echo "Clasificación de severidad:" >> $CARPETA/resumen.txt
cat $CARPETA/severidad.txt >> $CARPETA/resumen.txt

echo ""
echo "========================================="
echo "     ANALISIS COMPLETADO - GOOD DAY      "
echo "========================================="
echo "Reporte guardado en: $CARPETA"
