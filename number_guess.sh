#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

MAIN(){
  SECRET_NUMBER=$((RANDOM % 1001))

  echo "Enter your username:"
  read USERNAME

  USER_ID=$(GET_USER "$USERNAME")
  
  # no existe
  if [[ -z $USER_ID ]]
  then
    INSERT_USER=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME');")
    if [[ $INSERT_USER == 'INSERT 0 1' ]]
    then
      USER_ID=$(GET_USER "$USERNAME")
      echo "Welcome, $USERNAME! It looks like this is your first time here."
    fi
  else
    GET_SCORES_USER=$($PSQL "SELECT COUNT(game_id) AS total_games, MIN(guesses) AS best_score FROM games WHERE user_id = $USER_ID GROUP BY user_id ")

    # tiene scores, hago la logica
    if [[ ! -z $GET_SCORES_USER ]]
    then
      # TODO: HACER LA LOGICA PARA OBTENER EN DOS VARIABLES diferentes el valor
      IFS='|' read -r GAMES_PLAYED BEST_GAME <<< "$GET_SCORES_USER"
      #GAMES_PLAYED=0
      #BEST_GAME=0
    else
      GAMES_PLAYED=0
      BEST_GAME=0
    fi
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi

  # aqui va la logica del juego
  echo "Guess the secret number between 1 and 1000:";
  read NUMBER_INPUT
  COUNTER=1;

  while (( NUMBER_INPUT != SECRET_NUMBER ))
  do
    if  [[ ! $NUMBER_INPUT =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
      read NUMBER_INPUT
    elif (( NUMBER_INPUT > SECRET_NUMBER ))
    then
      (( COUNTER++ ))
      echo "It's lower than that, guess again:"
      read NUMBER_INPUT
    elif (( NUMBER_INPUT < SECRET_NUMBER ))
    then
      (( COUNTER++ ))
      echo "It's higher than that, guess again:"
      read NUMBER_INPUT
    fi
  done

  INSERT_GAME=$($PSQL "INSERT INTO games (user_id, guesses) VALUES ($USER_ID, $COUNTER);")
  if [[ $INSERT_GAME == 'INSERT 0 1' ]]
  then
    echo "You guessed it in $COUNTER tries. The secret number was $SECRET_NUMBER. Nice job!"
  fi
 
}

GET_USER(){
  if [[ $1 ]]
  then
    USERNAME_DATA=$($PSQL "SELECT user_id FROM users WHERE username = '$1' ")
    echo $USERNAME_DATA
  fi
}

MAIN