comp() { g++ -Wall -Wextra -Wshadow -Og $1 -o main.out; }
alias run='./main.out'
dbg() { g++ -Wall -Wextra -Wshadow -Og -DDBG -g -fsanitize=address,undefined -D_GLIBCXX_DEBUG $1 -o main.out; }
export ASAN_OPTIONS=handle_abort=1;
