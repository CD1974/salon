#!/bin/bash

# Asegúrate de que la variable PSQL sea exacta
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  echo -e "\nWelcome to My Salon, how can I help you?\n"

  # 1. Obtener servicios
  SERVICES=$($PSQL "SELECT service_id || ' ' || name FROM services")

  # 2. Mostrar lista (Formato exacto #) <service>)
  echo "$SERVICES" | while read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # 3. Leer entrada del usuario
  read SERVICE_ID_SELECTED

  # Validar selección
  case $SERVICE_ID_SELECTED in
    [1-9]*) 
      SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
      
      if [[ -z $SERVICE_NAME ]]
      then
        MAIN_MENU "I could not find that service. What would you like today?"
      else
        SERVICE_NAME_FORMATTED=$(echo $SERVICE_NAME | sed -r 's/^ *| *$//g')

        APPOINTMENT_LOGIC
      fi ;;
    *) MAIN_MENU "I could not find that service. What would you like today?" ;;
  esac
}

APPOINTMENT_LOGIC() {
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  # Buscar cliente
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  # Si no existe, pedir nombre e insertar
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "\nI don't have a record for that number, what's your name?"
    read CUSTOMER_NAME
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi

  # Obtener ID para la cita
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  
  # Limpiar variables para el mensaje final (QUITA ESPACIOS EXTRA)
  CLEAN_SERVICE=$(echo $SERVICE_NAME | sed -E 's/^ *| *$//g')
  CLEAN_NAME=$(echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')

  echo -e "\nWhat time would you like your $CLEAN_SERVICE, $CLEAN_NAME?"
  read SERVICE_TIME

  # Insertar la cita final
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  # Mensaje de confirmación exacto
  echo -e "\nI have put you down for a $CLEAN_SERVICE at $SERVICE_TIME, $CLEAN_NAME."
}

# ¡ESTA LÍNEA ES VITAL! Sin ella, el script no hace nada al ejecutarlo
MAIN_MENU