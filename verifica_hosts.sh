#!/bin/bash
DNS=8.8.8.8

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

    # adresele IPv4 intoarse de nslookup (fara linia serverului, care contine "#")
    adrese=$(nslookup "$nume" "$DNS" 2>/dev/null | grep "^Address:" | grep -v "#" | awk '{print $2}')

    if [ -z "$adrese" ]; then
        echo "Nu am putut verifica $nume (nslookup nu a raspuns)"
        continue
    fi

    # un nume poate avea mai multe adrese (ex. google.com) e corect daca a noastra e printre ele
    if echo "$adrese" | grep -qx "$ip"; then
        echo "OK: $nume -> $ip"
    else
        echo "Bogus IP for $nume in /etc/hosts!"
    fi
done
