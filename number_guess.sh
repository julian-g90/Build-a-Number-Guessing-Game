#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# generate a secret number between 1 and 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1))
NUMBER_OF_GUESS=0

# prompt the user for a username
echo "Enter your username:"
read USERNAME

# get user info 
USER_INFO=$($PSQL "SELECT games_played, best_game FROM user_info WHERE username = '$USERNAME'")

# if user doesn't exist
if [[ -z $USER_INFO ]]
then
  # welcome new user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_NAME=$($PSQL "INSERT INTO user_info(username) VALUES('$USERNAME')")
  PREVIOUS_GAMES_PLAYED=0
else
  # welcome user and give info
  IFS="|" read PREVIOUS_GAMES_PLAYED PREVIOUS_BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $PREVIOUS_GAMES_PLAYED games, and your best game took $PREVIOUS_BEST_GAME guesses."
fi

# prompt user for guess
echo "Guess the secret number between 1 and 1000:"

while [[ $GUESS_NUMBER != $SECRET_NUMBER ]]
do

  read GUESS_NUMBER
  (( NUMBER_OF_GUESS++ ))

  # compare user number to secret number
  if [[ ! $GUESS_NUMBER =~ ^[0-9]+$ ]]
  then
    # if not an integer
    echo "That is not an integer, guess again:"
  elif (( $GUESS_NUMBER > $SECRET_NUMBER ))
  then
    # if lower
    echo "It's lower than that, guess again:"
  elif (( $GUESS_NUMBER < $SECRET_NUMBER ))
  then
    # if higher
    echo "It's higher than that, guess again:"
  else
    # if user guess the secret number
    echo "You guessed it in $NUMBER_OF_GUESS tries. The secret number was $SECRET_NUMBER. Nice job!"
   
    # update number of games played
    GAMES_PLAYED=$(( $PREVIOUS_GAMES_PLAYED + 1 ))
    
    # update games played
    UPDATE_GAMES_PLAYED=$($PSQL "UPDATE user_info SET games_played=$GAMES_PLAYED WHERE username='$USERNAME' ")

    # update best games
    if [[ -z $PREVIOUS_BEST_GAME || $NUMBER_OF_GUESS -lt $PREVIOUS_BEST_GAME ]]
    then
      UPDATE_BEST_GAME=$($PSQL "UPDATE user_info SET best_game=$NUMBER_OF_GUESS WHERE username='$USERNAME' ")
    fi
  fi
done