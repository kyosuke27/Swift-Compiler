#!/bin/bash
assert(){
    expected="$1"
    input="$2"
    
    ./9ss "$input" > tmp.s 2>/dev/null
    cc -o tmp tmp.s
    ./tmp
    actual="$?"
    
    if [ "$actual" = "$expected" ]; then
        printf "\033[32mOK\033[0m  $input => $actual\n"
    else
        printf "\033[31mNG\033[0m  $input => $expected expected, but got $actual\n"
        exit 1
    fi
}

assert 0 0                  #0
assert 42 42                #42
assert 21 '5+20-4'          #21
assert 23 '5 + 22 - 4'      #23
assert 41 " 12 + 34 - 5 "   #41

printf "\033[32mAll OK\033[0m\n"
