comp() { g++ -Wall -Wextra -Wshadow $1 -o main.out; }
dbg() { g++ -Wall -Wextra -Wshadow -DDBG -g -fsanitize=address,undefined -D_GLIBCXX_DEBUG $1 -o main.out; }
export ASAN_OPTIONS=handle_abort=1;
