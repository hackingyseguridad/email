#!/bin/sh
# smtp_enum.sh - Enumeración básica de usuarios SMTP (puerto 25)
# Compatible con Bash 1.0.x / sh POSIX antiguo
# Uso: ./enumsmtp.sh <IP_servidor> <fichero_usuarios>

# ---------- Comprobación de argumentos ----------
if [ $# -ne 2 ]; then
    echo "Uso: $0 <IP_servidor> <fichero_usuarios>"
    echo "Ejemplo: $0 192.168.1.10 usuarios.txt"
    exit 1
fi

SERVIDOR="$1"
FICHERO="$2"

if [ ! -f "$FICHERO" ]; then
    echo "[!] El fichero $FICHERO no existe."
    exit 1
fi

# ---------- Comprobar que existe nc (netcat) ----------
if ! command -v nc >/dev/null 2>&1; then
    echo "[!] Se necesita 'nc' (netcat) instalado."
    exit 1
fi

echo "=============================================="
echo " Enumeración SMTP - Servidor: $SERVIDOR:25"
echo " Lista de usuarios: $FICHERO"
echo "=============================================="
echo ""

# ---------- Bucle principal ----------
# Se lee el fichero línea por línea (compatible sh antiguo)
while read USUARIO
do
    # Saltar líneas vacías y comentarios
    case "$USUARIO" in
        ""|\#*) continue ;;
    esac

    # Enviar VRFY al servidor y capturar respuesta
    RESPUESTA=$(printf "VRFY %s\r\nQUIT\r\n" "$USUARIO" | nc -w 5 "$SERVIDOR" 25 2>/dev/null)

    # Extraer primera línea de respuesta SMTP (código)
    CODIGO=$(echo "$RESPUESTA" | head -n 1)

    case "$CODIGO" in
        25[0-2]*)
            # 250 = usuario existe / 251 = se reenviará / 252 = no verificable pero aceptado
            echo "[+] EXISTE       : $USUARIO  -> $CODIGO"
            ;;
        550*|551*|553*)
            # Usuario no existe
            echo "[-] NO EXISTE    : $USUARIO  -> $CODIGO"
            ;;
        *)
            echo "[?] INDETERMINADO: $USUARIO  -> $CODIGO"
            ;;
    esac

done < "$FICHERO"

echo ""
echo "=============================================="
echo " Enumeración finalizada."
echo "=============================================="
exit 0
