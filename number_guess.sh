#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# is this a returning user? Retrieve the number of games played so far plus their best game
RETURNING_USER=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")
GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM users INNER JOIN games USING(user_id) WHERE username='$USERNAME'")
BEST_GAME=$($PSQL "SELECT MIN(number_guesses) FROM users INNER JOIN games USING(user_id) WHERE username='$USERNAME'")

# if not found, do an insert
if [[ -z $RETURNING_USER ]]
  then
    INSER_USER_DATA=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME')")
    echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
  else
  echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.\n"
fi

SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))
echo "$SECRET_NUMBER"
GUESS=1
echo -e "\nGuess the secret number between 1 and 1000:\n"

while read NUM
  do
    if [[ ! $NUM =~ ^[0-9]+$ ]]
      then
      echo -e "\nThat is not an integer, guess again:\n"
      else
      if [[ $NUM -eq $SECRET_NUMBER ]]
        then
        break;
        else
          if [[ $NUM -gt $SECRET_NUMBER ]]
            then
              echo -e "\nIt's lower than that, guess again:\n"
            elif [[ $NUM -lt $SECRET_NUMBER ]]
            then
              echo -e "\nIt's higher than that, guess again:\n"
          fi
      fi
    fi
    GUESS=$(( $GUESS + 1 ))
done

if [[ $GUESS == 1 ]]
  then
    echo -e "\nYou guessed it in $GUESS try. The secret number was $SECRET_NUMBER. Nice job!\n"
  else
    echo -e "\nYou guessed it in $GUESS tries. The secret number was $SECRET_NUMBER. Nice job!\n"
fi

# get the user id for the insert
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
INSERT_GAME_DATA=$($PSQL "INSERT INTO games (number_guesses, user_id) VALUES ($GUESS, $USER_ID)")
