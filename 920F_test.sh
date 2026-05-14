#!/bin/bash
set -e

CASES=(
"./tests/Munk/MunkS"
"./tests/arctic/arcticS"
"./tests/head/headS"
"./tests/BroadBand/MunkS_500Hz"
"./tests/BroadBand/MunkS"
)

echo "Case,Avg_real(s),Avg_user(s),Avg_sys(s)" > 920F_test_result.csv

for case in "${CASES[@]}"; do

    total_real=0
    total_user=0
    total_sys=0

    for i in 1 2 3; do
    
        output=$( { time -p ./Scooter/scooter.exe $case > /dev/null; } 2>&1 )
    
        real=$(echo "$output" | awk '/^real/ {print $2}')
        user=$(echo "$output" | awk '/^user/ {print $2}')
        sys=$(echo "$output"  | awk '/^sys/  {print $2}')
    
        total_real=$(awk -v a="$total_real" -v b="$real" 'BEGIN{print a+b}')
        total_user=$(awk -v a="$total_user" -v b="$user" 'BEGIN{print a+b}')
        total_sys=$(awk -v a="$total_sys" -v b="$sys"  'BEGIN{print a+b}')
    
    done

    avg_real=$(awk -v a="$total_real" 'BEGIN{print a/3}')
    avg_user=$(awk -v a="$total_user" 'BEGIN{print a/3}')
    avg_sys=$(awk -v a="$total_sys"  'BEGIN{print a/3}')

    echo "$case,$avg_real,$avg_user,$avg_sys" >> 920F_test_result.csv

done

echo "Baseline test finished. Result saved to .csv"