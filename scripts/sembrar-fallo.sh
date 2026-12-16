#!/usr/bin/env bash
# Laboratorio 8: siembra un fallo en TU namespace para que lo diagnostiques.
# Es un reto: el contenido de cada fallo va codificado a propósito. Uso: ./scripts/sembrar-fallo.sh 1   (1, 2, 3 o 4)
set -euo pipefail
: "${ALUMNO:?Falta ALUMNO: ejecuta source curso.env}"
: "${ACR:?Falta ACR: ejecuta source curso.env}"
N="${1:?Indica el número de fallo: ./scripts/sembrar-fallo.sh 1}"
case "$N" in
  1) B64="H4sIAAAAAAAC/4VUy04cMRC871e0xAUk3o8ITU4oJAgJCAIp16jX08tY8biN7UHhc/iGHCLlmP2xlHfCMpOEjQ8w225XV1W3vUYXPNXIWaNVOqaf32nGzintbdP7RJ2nKFkr8koI8jRyooZTZvydSkSstnznNWVruNbtCQf7SWKy6iviENLOw97ki/V1RacSnD624vOklcw1Z64mRJ5bKakW3w6YLpUolcN9OAUxJRRxHkVSRQf06loj082ffAZNo8Hi33rQOm3QfWclSiLx1HI0DQMxiRMD5X3BlrNpLgYMXjisKCduIAyIpKYLTLXAr0SlNoh4kmLZQh6gs7TBcYZsWqUEOT5b5xZocJcLXE914F9ZbsT6v7zX+gNDWFrH71uJD9aAOVOXEObI8Av0c2S0Om0sCjz3o6yyx9aj4c+RrVFD+2VbvkPo5N3N54uPZ+dXO+y61usVPoKtHg6WiUFjHsjYesG/xg4av7u7O3Kok5i19BTs7zuBzaZDb4uCk+tzCAR1jCh2C5J4qTUu4aNwDeyUrqNO/27GorfFmqQY8yjGToVynD/NrFGMGftaqSjYaYRdbpCSgvpaJi8YTc7hTHI1GQIHzk01PDneXSodhK232bI7FcePtwItNa7B/iAhCO5vvdw6GohM2kUjacghCsxKsPqV6dCFmRhmnMZM/B4FAx8Mx2db4DqeB6+1jvib0IHaUTsKttJqfKzozeGlHWw429qcqn+m7u0fX9o/mWUxTelnn2W5omQL3dTBAN6kUaN7AbDOWF6WEP/wIWpbvf5+qJ/Zuy6ysfNvfnGRmTJHfBy+LeV4/qPIJvlqU5bNUsXiBYw8nluAXHK4kdlY3vJ2bPU5o00NGQ8nuwpz1skAL4nBO7wCrE/QtAruF6TXP+3sBQAA" ;;
  2) B64="H4sIAAAAAAAC/zWNvU7DMBSFdz/FVbrAQCKYkDcrBBpIEymmZYxuarcYknsj2+XV2HkyHCSWM5zv/GygwZE9RvaO4R5+vuGE08Rwl0MV4ELgbWQJxJBMHD0GeMcQMeloffKMwzNxiO6IhnOBiztYHxyThK9b8enISCiZTu68w0XMNqLBiFIAEM5WQircHP+4+Adl1+uh6+unupWQ6Tc17PtmKPe97rKEd1Wr1XOV0JYnBGODsaBeNFzhdJmJ2/Z6jT2oVzU81s0aLHBZinW+oHSffwSmTPwCW6fM6/wAAAA=" ;;
  3) B64="H4sIAAAAAAAC/x3OsWrDQAwG4P2e4ofMCQ5ewq0lQ6FDIJBdttX0iHM6JCWlT5Y9T1bZixDf/wu0wRcNouSiRXDA+4VvmmdBv8PR8KhQdsmogkAalAw/ZE4xB9awqdC1inkZaZJdolYurFakZjz36VbqlHFmfZaR052dJnLKCah054yoJ2s8LuJ/LeRjfpizfp5CjGce47UlRXTberD95SGgibotyXZdMw7dWnPSK/tppb7ruvQP7S8aguQAAAA=" ;;
  4) B64="H4sIAAAAAAAC/4VUTU8cMQy976+wxAUkvksrND2h0iIkoAikXitvxstEzcQhyazKz+E39FCpx+4f68tOWWbass1hN2M7z8/PTjbogqcaOWu0Ssf08zvN2DmlI9rUYKx6dlu79D5R5ylK1oq8Evw8jZyo4ZQZv1OJsNWW77ymbA3XujvhYD9JTMCoiENIe/ODyRfr64pOJTh9aMXnSSuZa85cTYg8t1JCLfYOmC4VK5XDvTkFMcUUcR5JUgXGL64NMt3i0WfQNBos/jaD1mmL7jsrURKJp5ajaRiISZwYiNAnbDmb5mLA4JnDmnTiBoUBkdR0gakW6JWo5AYRT1IkW5YH6CxtcJxRNq2rBDE+W+eWaFCXC1xPdaBfWW7E+r+8N/oDQ1jaxPetxLk1YM7UJZg5MvQC/RwZrU5bywRP/Sir+Nh6NPzJsjNqaL9sy3cwnby7+Xzx8ez8ao9d13q9wibYan64Cgwa86CMnWf8a3gqerW/vz9SqJOYtfQU7O87gcymQ29LBSfX5ygQ1DGi8BYk8VJrXMFH4RrYKV1Hnf7djGVvizRJMeZRjJ0K5bh4nFmjGDP2tVKpYK8RdrlBSArqa5k8YzQ5hzPJ1WQIHDg31fDk2LuqdGC23mbL7lQcP9wKaqlxDQ4HAUFwleuV6/WgyKRdNJKGHKJArASpX5gOXYqJYcZpzMTvUTDQwXB8kgWq43nwWuuIvwkdqL1uR8ZWWo0PFb05urQDh7Otzan6Z+jB4fGl/ZNZFtOUfvZRlitKttBNHQTgbRo1ui8A0hnLqxTi5x+ittXL74f6mb3rIhu7+OaXF5kpc8Tm6G1Jx4sfpWySrzZl2S5ZLF7AyOO5BcglhxuZjctb3Y6dPmbk1JCXj2+FOetkgJfE4B1eA9YHaFoH9wt9gt2+9wUAAA==" ;;
  *) echo "No existe el fallo $N (usa 1, 2, 3 o 4)"; exit 1 ;;
esac
echo "$B64" | base64 -d | gunzip \
  | sed -e "s|ACR_LOGIN|$ACR.azurecr.io|g" -e "s|alumnoNN|$ALUMNO|g" -e "s|SWA_URL_CURSO|${SWA_URL:-*}|g" \
  | kubectl apply -f - >/dev/null
if [ "$N" = "2" ]; then kubectl rollout restart deployment/api >/dev/null; fi
echo "Fallo $N sembrado. Vuelve a la guía y empieza por el síntoma."
