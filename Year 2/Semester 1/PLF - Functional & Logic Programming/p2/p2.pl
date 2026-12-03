% - Helper Predicate: Check if a number is prime 
is_prime(2) :- !.
is_prime(3) :- !.        
is_prime(N) :- 
    N > 3,                
    N mod 2 =\= 0, 
    \+ has_factor(N, 3).

% has_factor remains exactly the same
has_factor(N, Factor) :- 
    N mod Factor =:= 0, !.
has_factor(N, Factor) :- 
    Factor * Factor < N, 
    NextFactor is Factor + 2, 
    has_factor(N, NextFactor).


% - Part A: Duplicate prime numbers in a simple list 

% - base case
duplicate_primes([], []).

% If the head of the list is prime, add it twice to the result.
duplicate_primes([H|T], [H, H | R]) :-
    is_prime(H), !,
    duplicate_primes(T, R).

% If the head is not prime, add it once and continue.
duplicate_primes([H|T], [H | R]) :-
    duplicate_primes(T, R).



% - Part B: Process a heterogeneous list

% Base case: empty list results in an empty list.
process_hetero([], []).

% If the head is a list, apply duplicate_primes/2 to it.
process_hetero([H|T], [ProcessedHead | R]) :-
    is_list(H), !,
    duplicate_primes(H, ProcessedHead),
    process_hetero(T, R).

% If the head is an integer (not a list), keep it exactly as it is.
process_hetero([H|T], [H | R]) :-
    process_hetero(T, R).