# !/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table --tuples-only -c"

USER_INPUT=$1

# check if output is empty
if [[ -z $USER_INPUT ]]
then
  echo Please provide an element as an argument.
else
  # check if user input was an atomic number
  if [[ ! $USER_INPUT =~ ^[0-9]+$ ]]
  then
    SEARCH="symbol='$USER_INPUT' OR name='$USER_INPUT'"
  else
    SEARCH="elements.atomic_number=$USER_INPUT"
  fi
  INFORMATION=$($PSQL "SELECT elements.atomic_number, symbol, name, atomic_mass, melting_point_celsius, boiling_point_celsius, type
      FROM elements LEFT JOIN properties ON elements.atomic_number = properties.atomic_number LEFT JOIN types ON properties.type_id = types.type_id
        WHERE $SEARCH")
  
  # if information was found
  if [[ -n $INFORMATION ]]
  then
    # parse information
    IFS=' | '
    read ATOMIC_NUMBER SYMBOL NAME ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE <<<$INFORMATION
    #The element with atomic number 1 is Hydrogen (H). It's a nonmetal, with a mass of 1.008 amu. Hydrogen has a melting point of -259.1 celsius and a boiling point of -252.9 celsius.
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  else
    echo I could not find that element in the database.
  fi
fi