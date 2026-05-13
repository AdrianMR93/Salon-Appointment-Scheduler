#! /bin/bash

# Obtener conexión con base de datos
PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"


# Imprimir opciones
echo -e "\n~~ Select one opcion ~~\n"

# Crear el main_menu
MAIN_MENU () {

  # Comprobar si hay una entrada
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # Modificar entrada para que id cuadre con formato
  echo "$($PSQL "SELECT * FROM services")" | sed 's/|/) /'

  # Leer entrada que se quiere seleccionar
  read SERVICE_ID_SELECTED

  # Obtener los id services disponibles
  ID_DISPONIBLE=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  if [[ -z $ID_DISPONIBLE ]]
  then
    MAIN_MENU "Servicio no disponible"
  else
  MAIN_OPCION "$SERVICE_ID_SELECTED"
  fi

}

# Variable para opción
MAIN_OPCION() {

  SERVICE_ID_SELECTED=$1

  # Solicitar telefono
  echo "Introduce el teléfono de reserva"

  read CUSTOMER_PHONE

  # Validar si telefono esta en la base de datos para obtener el customer_id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  # Validar opción y comprobar si hay coincidencia con id del servicio
  if [[ -z $CUSTOMER_ID ]]
  then

    # Solcitar Nombre para gravar todo los datos juntos
    echo -e "\nIntroduce Nombre de reserva"
    read CUSTOMER_NAME

    # Grabar telefono y nombre
    NEW_CUSTOMER=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
    
    # Actualizar el customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
   
  fi

  # Solicitar hora e introducirla grabando datos
    echo -e "\nA qué hora quiere el servicio?"
    read SERVICE_TIME
    NEW_SERVICE=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  # Nombre del servicio selecionado
  NAME_SERVICE=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID")

  if [[ $NEW_SERVICE == "INSERT 0 1"  ]]
  then
    echo -e "\nI have put you down for a $NAME_SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

MAIN_MENU
