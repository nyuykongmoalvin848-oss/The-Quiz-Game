#!/bin/bash

HIGHSCORES_FILE="highscores.txt"
Questions="./questions.txt"  

if [[ "$1" == "highscores" ]]; then
    echo "HIGH SCORES"
   
if [[ -f "$HIGHSCORES_FILE" ]]; then
    sort -t'|' -k2,2rn "$HIGHSCORES_FILE" | head -n 5
fi
    exit 0
elif [[ "$1" == "practice" ]]; then
    PRACTICE=true
    echo " Practice Mode"
fi

if [[ ! -f "$Questions" ]]; then
    echo "File is missing"
    exit 1
elif [[ ! -s "$Questions" ]]; then
    echo "File is empty"
    exit 1
fi 

    read -rp "Enter User name: " username </dev/tty


TOTAL_COUNT=$(grep -c "^" "$Questions")
TOTAL_QUESTIONS=0
Correct_COUNT=0
Wrong_COUNT=0
STREAK=0
MAX_STREAK=0

while IFS= read -r line || [[ -n "$line" ]]; do
    clear
   
    IFS='|' read -ra parts <<< "$line"
   
    ((TOTAL_QUESTIONS++))
    FIRST_ATTEMPT=true

    echo "Question $TOTAL_QUESTIONS of $TOTAL_COUNT"
    echo "question_text: ${parts[0]}"
    echo "option_a: ${parts[1]}"
    echo "option_b: ${parts[2]}"
    echo "option_c: ${parts[3]}"
    echo "option_d: ${parts[4]}"

    ans=""

until [[ "$ans" == "A" || "$ans" == "B" || "$ans" == "C" || "$ans" == "D" ]]; do
    if ! read -rp "Enter your answer (A, B, C, D): " ans </dev/tty; then
        echo -e "\nInput stream closed. Exiting quiz."
        break 2
    fi
        ans=${ans^^}
        
    if [[ "$ans" == "A" || "$ans" == "B" || "$ans" == "C" || "$ans" == "D" ]]; then
    if [[ "$ans" == "${parts[5]}" ]]; then
        echo -e "\e[32mCorrect!\e[0m"
        ((Correct_COUNT++)) 
       
    if [[ "$FIRST_ATTEMPT" == true ]]; then
        ((STREAK++))
    if [[ "$STREAK" -gt "$MAX_STREAK" ]]; then
        MAX_STREAK="$STREAK"
    fi
    fi
    else
    ((Wrong_COUNT++))
        STREAK=0
        FIRST_ATTEMPT=false
        
    if [[ "$PRACTICE" == true ]]; then
        echo "Incorrect. The correct answer was ${parts[5]}"
    else
        echo -e "\e[31mWrong. Try again\e[0m"        
        ans="" 
    fi
    fi
    else
        echo "Invalid input. Please enter A, B, C, or D."
    fi
done
    
    if ! read -rp "Press Enter to continue." </dev/tty; then
    break
    fi
       echo ""

done < <(shuf "$Questions")

    if [[ "$PRACTICE" == true ]]; then 
       echo "Practice is over. Scores are not saved"
    else 
       echo "Quiz finished"
    if [[ $TOTAL_QUESTIONS -gt 0 ]]; then
        percentage=$(( (Correct_COUNT * 100 ) / TOTAL_QUESTIONS ))
    else
        percentage=0
    fi
        echo "Correct: $Correct_COUNT Incorrect: $Wrong_COUNT longest streak: $MAX_STREAK Final score: $percentage%"
        echo "$username|$percentage|$Correct_COUNT/$TOTAL_QUESTIONS|$(date "+%Y-%m-%d")" >> "$HIGHSCORES_FILE"
    fi
