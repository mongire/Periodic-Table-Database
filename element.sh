#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z  $1 ]] 
then
	echo "Please provide an element as an argument."
else
  # argument type determination
  ARGUMENT_IS_NUMBER=false
  if [[ -z "$(echo "$1" | sed -E 's/[0-9]+//g')" ]]
  then 
    ARGUMENT_IS_NUMBER=true
  fi
  # querying database depending on argument type 
  if [[ $ARGUMENT_IS_NUMBER == true ]]
  then
    RESULT_QUERY=$($PSQL "SELECT atomic_number, symbol, name, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number = '$1';")
  else
    RESULT_QUERY=$($PSQL "SELECT atomic_number, symbol, name, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1';")
  fi
  # check if the argument doesn't exit in database
  if [[ -z $RESULT_QUERY ]] 
  then 
    echo "I could not find that element in the database."
  else
  # output fomatting 
  read ATOMIC_NUMBER SYMBOL NAME TYPE ATOMIC_MASS MELTING_POINT_CELSIUS BOILING_POINT_CELSIUS <<< $(echo "$RESULT_QUERY" | sed 's/|/ /g')
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT_CELSIUS celsius and a boiling point of $BOILING_POINT_CELSIUS celsius."
  fi
fi