#!/bin/bash
# Utilizare: ./verifica_hosts.sh [server_dns]  
#folosesc (implicit 8.8.8.8)


# valid_ip NUME IP DNS
# intoarce 0 daca NUME se rezolva la IP folosind serverul DNS dat,
#          1 daca adresa nu corespunde,
#          2 daca nslookup nu a raspuns
valid_ip()
{
    local nume=$1
    local ip=$2
    local dns=$3
    local adrese

    adrese=$(nslookup "$nume" "$dns" 2>/dev/null | grep "^Address:" | grep -v "#" | awk '{print $2}')

    if [ -z "$adrese" ]; then
        return 2
    fi

    echo "$adrese" | grep -qx "$ip"
}

DNS=${1:-8.8.8.8}

cat /etc/hosts | while read ip nume rest
do
    # sar peste toate liniile goale si comentarii
    if [ -z "$ip" ] || [[ "$ip" == \#* ]]; then
        continue
    fi

    # sar peste adresele locale (127.x.x.x) si IPv6 (contin ":")
    if [[ "$ip" == 127.* ]] || [[ "$ip" == *:* ]]; then
        continue
    fi

    valid_ip "$nume" "$ip" "$DNS"
    case $? in
        0) echo "OK: $nume -> $ip" ;;
        1) echo "Bogus IP for $nume in /etc/hosts!" ;;
        2) echo "Nu am putut verifica $nume (nslookup nu a raspuns)" ;;
    esac
done
