#! /bin/bash

  

set -euo pipefail

  

run_sql() {

  psql --username=freecodecamp --dbname=salon -qAt -v ON_ERROR_STOP=1 "$@"

}

  

show_services() {

  run_sql <<'SQL'

SELECT service_id || ') ' || name FROM services ORDER BY service_id;

SQL

}

  

echo

echo "~~~~~ MY SALON ~~~~~"

echo

echo "Welcome to My Salon, how can I help you?"

echo

show_services

  

read SERVICE_ID_SELECTED

while [[ ! "$SERVICE_ID_SELECTED" =~ ^[0-9]+$ ]] || \

  [[ -z "$(run_sql -v service_id="$SERVICE_ID_SELECTED" <<'SQL'

SELECT service_id FROM services WHERE service_id = :'service_id'::integer;

SQL

)" ]]; do

  echo

  echo "I could not find that service. What would you like today?"

  show_services

  read SERVICE_ID_SELECTED

done

  

echo

echo "What's your phone number?"

read CUSTOMER_PHONE

  

CUSTOMER_ID=$(run_sql -v phone="$CUSTOMER_PHONE" <<'SQL'

SELECT customer_id FROM customers WHERE phone = :'phone';

SQL

)

  

if [[ -z "$CUSTOMER_ID" ]]; then

  echo

  echo "I don't have a record for that phone number, what's your name?"

  read CUSTOMER_NAME

  CUSTOMER_ID=$(run_sql -v name="$CUSTOMER_NAME" -v phone="$CUSTOMER_PHONE" <<'SQL'

INSERT INTO customers (name, phone) VALUES (:'name', :'phone') RETURNING customer_id;

SQL

)

else

  CUSTOMER_NAME=$(run_sql -v customer_id="$CUSTOMER_ID" <<'SQL'

SELECT name FROM customers WHERE customer_id = :'customer_id'::integer;

SQL

)

fi

  

SERVICE_NAME=$(run_sql -v service_id="$SERVICE_ID_SELECTED" <<'SQL'

SELECT name FROM services WHERE service_id = :'service_id'::integer;

SQL

)

  

echo

echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"

read SERVICE_TIME

  

run_sql -v customer_id="$CUSTOMER_ID" -v service_id="$SERVICE_ID_SELECTED" -v service_time="$SERVICE_TIME" <<'SQL'

INSERT INTO appointments (customer_id, service_id, time) VALUES (:'customer_id'::integer, :'service_id'::integer, :'service_time');

SQL

  

echo

echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."