% Parent-child relationships (child_of/2)
child_of(patty, jacqueline).
child_of(selma, jacqueline).
child_of(marge, jacqueline).
child_of(marge, abe).
child_of(homer, abe).
child_of(homer, mona).
child_of(bart, homer).
child_of(bart, marge).
child_of(lisa, homer).
child_of(lisa, marge).
child_of(maggie, homer).
child_of(maggie, marge).

% Gender information (male/1, female/1)
male(abe).
male(homer).
male(bart).

female(jacqueline).
female(mona).
female(patty).
female(selma).
female(marge).
female(lisa).
female(maggie).

% Age information (age_is/2)
age_is(jacqueline, 90).
age_is(abe, 87).
age_is(mona, 64).
age_is(patty, 46).
age_is(selma, 46).
age_is(marge, 40).
age_is(homer, 38).
age_is(bart, 10).
age_is(lisa, 8).
age_is(maggie, 1).


% Define father_of/2 and mother_of/2 using child_of/2
father_of(F, C) :- male(F), child_of(C, F).
mother_of(M, C) :- female(M), child_of(C, M).

% Define sibling_of/2
sibling_of(X, Y) :-
    child_of(X, P),
    child_of(Y, P),
    X \= Y.

% Define grandparent_of/2
grandparent_of(GP, C) :-
    child_of(C, P),
    child_of(P, GP).

% Define aunt_of/2
aunt_of(A, C) :-
    female(A),
    sibling_of(A, P),
    child_of(C, P).


% Define parent_of/2
parent_of(P) :- child_of(_, P).

% Using findall to collect all parents
find_unique_parents(List) :-
    findall(P, parent_of(P), Parents),
    sort(Parents, List).

% Using setof to collect unique parents
set_of_parents(List) :-
    setof(P, parent_of(P), List).
    % setof removes duplicates

older_than(X, Y) :-
    age_is(X, AgeX),
    age_is(Y, AgeY),
    AgeX > AgeY.

younger_than(X, Y) :-
    age_is(X, AgeX),
    age_is(Y, AgeY),
    AgeX < AgeY.


twin_of(X, Y) :-
    sibling_of(X, Y),
    age_is(X, Age),
    age_is(Y, Age),
    X \= Y.

baby(X) :-
    age_is(X, Age),
    Age < 2.

% Define senior citizen
senior_citizen(X) :-
    age_is(X, Age),
    Age > 75.

:- discontiguous find_path/3.

% Define bidirectional connections in the house
connected(outside, porch1).
connected(porch1, outside).
connected(porch1, kitchen).
connected(kitchen, porch1).
connected(kitchen, living_room).
connected(living_room, kitchen).
connected(living_room, corridor).
connected(corridor, living_room).
connected(corridor, wc).
connected(wc, corridor).
connected(corridor, bedroom).
connected(bedroom, corridor).
connected(corridor, master_bedroom).
connected(master_bedroom, corridor).
connected(living_room, porch2).
connected(porch2, living_room).
connected(porch2, outside).
connected(outside, porch2).

% Depth-first search
find_path(Start, Destination, Path) :-
    dfs(Start, Destination, [Start], Path).

dfs(Destination, Destination, Visited, Path) :-
    reverse(Visited, Path).

dfs(Current, Destination, Visited, Path) :-
    connected(Current, Next),
    \+ member(Next, Visited), % Avoid cycles
    dfs(Next, Destination, [Next | Visited], Path).

% Error handling
find_path(Start, _, _) :-
    \+ connected(Start, _),
    format("Error: ~w is not valid.~n", [Start]), fail.

find_path(_, Destination, _) :-
    \+ connected(_, Destination),
    format("Error: ~w is not a valid destination.~n", [Destination]), fail.

find_meeting_paths(Origin1, Origin2, Destination, CombinedPath) :-
    % Find a path from Origin1 to Destination
    find_path(Origin1, Destination, Path1),
    % Find a path from Origin2 to Destination
    find_path(Origin2, Destination, Path2),
    % Create a clean representation with commas
    create_comma_output(Origin1, Origin2, Destination, Path1, Path2, CombinedPath).

% Create a clean output
create_comma_output(Origin1, Origin2, Destination, Path1, Path2, CombinedPath) :-
    % Convert paths to comma-separated strings
    path_to_commas(Path1, Path1Str),
    path_to_commas(Path2, Path2Str),
    % Format the combined result
    format(atom(CombinedPath), "Meeting at ~w:~n  From ~w: ~w~n  From ~w: ~w",
           [Destination, Origin1, Path1Str, Origin2, Path2Str]).

% Convert a path list to a comma-separated string
path_to_commas(Path, PathStr) :-
    atomic_list_concat(Path, ', ', PathStr).

% Finding shortest meeting paths
find_shortest_meeting_paths(Origin1, Origin2, Destination, CombinedPath) :-
    % Find all paths from Origin1 to Destination with their lengths
    findall(Path1-Len1,
            (find_path(Origin1, Destination, Path1), length(Path1, Len1)),
            AllPaths1),
    % Sort to get the shortest path from Origin1
    sort(2, @=<, AllPaths1, [ShortestPath1-_|_]),

    % Find all paths from Origin2 to Destination with their lengths
    findall(Path2-Len2,
            (find_path(Origin2, Destination, Path2), length(Path2, Len2)),
            AllPaths2),
    % Sort to get the shortest path from Origin2
    sort(2, @=<, AllPaths2, [ShortestPath2-_|_]),

    % Create clean output
    create_comma_output(Origin1, Origin2, Destination, ShortestPath1, ShortestPath2, CombinedPath).
