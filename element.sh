#!/bin/bash
# element.sh

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

if [[ $1 =~ ^[0-9]+$ ]]
then
  RESULT=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
                  FROM elements e
                  JOIN properties p USING(atomic_number)
                  JOIN types t ON p.type_id=t.type_id
                  WHERE e.atomic_number=$1;")
else
  RESULT=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
                  FROM elements e
                  JOIN properties p USING(atomic_number)
                  JOIN types t ON p.type_id=t.type_id
                  WHERE e.symbol ILIKE '$1' OR e.name ILIKE '$1';")
fi

if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
else
  IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$RESULT"
  ATOMIC_NUMBER=$(echo $ATOMIC_NUMBER | xargs)
  NAME=$(echo $NAME | xargs)
  SYMBOL=$(echo $SYMBOL | xargs)
  TYPE=$(echo $TYPE | xargs)
  MASS=$(echo $MASS | xargs)
  MELT=$(echo $MELT | xargs)
  BOIL=$(echo $BOIL | xargs)
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
fi
