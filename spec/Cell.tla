---------------------------- MODULE Cell ----------------------------
\* A model of one cell (one piece of work) and two chats, "A" and "B".
\* TLC tries every possible order of the actions below.

\* Gives us numbers, + and <.
EXTENDS Naturals

\* Settings chosen in the .cfg file:
\* CheckBaseOnSubmit: TRUE means Submit refuses a chat with an old view.
\* MaxTip: highest commit number, so the search stays finite.
CONSTANTS CheckBaseOnSubmit, MaxTip

\* The things that change over time.
VARIABLES
    owner,       \* who holds the cell: "none", "A" or "B"
    tip,         \* number of the newest commit on the cell's branch
    seen,        \* for each chat, the newest commit it got (0 = nothing)
    expired,     \* TRUE once the owner's lease has run out
    submitted,   \* TRUE once the cell has been handed in
    staleSubmit  \* TRUE if a chat that was not the owner handed it in

\* All variables together, as one list.
vars == <<owner, tip, seen, expired, submitted, staleSubmit>>

\* The two chats.
Chats == {"A", "B"}

\* The starting state: nobody owns the cell and nothing has happened.
Init ==
    /\ owner = "none"                  \* no owner yet
    /\ tip = 0                         \* no commits yet
    /\ seen = [c \in Chats |-> 0]      \* neither chat has seen anything
    /\ expired = FALSE                 \* no lease has run out
    /\ submitted = FALSE               \* not handed in
    /\ staleSubmit = FALSE             \* nothing has gone wrong

\* In the actions, a name with ' is the value after the step.
\* Lines without ' are conditions that must hold for the step to happen.
\* UNCHANGED lists what the step leaves alone.

\* Chat c takes a cell that nobody owns.
Claim(c) ==
    /\ owner = "none"                  \* only if free
    /\ owner' = c                      \* c becomes the owner
    /\ tip' = 1                        \* the first commit
    /\ seen' = [seen EXCEPT ![c] = 1]  \* c has seen it
    /\ UNCHANGED <<expired, submitted, staleSubmit>>

\* Chat c adds a commit.
Write(c) ==
    /\ owner # "none"                  \* the cell is taken
    /\ ~submitted                      \* and not handed in yet
    /\ tip < MaxTip                    \* stay within the search limit
    /\ seen[c] = tip                   \* c is up to date
    /\ tip' = tip + 1                  \* one more commit
    /\ seen' = [seen EXCEPT ![c] = tip + 1]  \* c has seen it
    /\ expired' = FALSE                \* writing renews the lease
    /\ UNCHANGED <<owner, submitted, staleSubmit>>

\* The owner's lease runs out. This can happen at any moment.
Expire ==
    /\ owner # "none"                  \* there is a lease
    /\ ~expired                        \* that has not run out yet
    /\ expired' = TRUE                 \* now it has
    /\ UNCHANGED <<owner, tip, seen, submitted, staleSubmit>>

\* Chat c takes the cell from an owner whose lease ran out.
TakeOver(c) ==
    /\ expired                         \* only after the lease ran out
    /\ ~submitted                      \* and before it is handed in
    /\ owner # c                       \* c is not already the owner
    /\ tip < MaxTip                    \* stay within the search limit
    /\ owner' = c                      \* c is the new owner
    /\ tip' = tip + 1                  \* the takeover is a commit too
    /\ seen' = [seen EXCEPT ![c] = tip + 1]  \* only c has seen it
    /\ expired' = FALSE                \* c gets a fresh lease
    /\ UNCHANGED <<submitted, staleSubmit>>

\* Chat c hands the cell in.
Submit(c) ==
    /\ ~submitted                      \* only once
    /\ seen[c] > 0                     \* c has worked on this cell
    /\ tip > 1                         \* there is more than the first commit
    /\ CheckBaseOnSubmit => seen[c] = tip  \* if checking, c is up to date
    /\ submitted' = TRUE               \* the cell is handed in
    /\ staleSubmit' = (owner # c)      \* remember if c was not the owner
    /\ UNCHANGED <<owner, tip, seen, expired>>

\* One step of the system: any one action, by either chat.
Next ==
    \/ Expire
    \/ \E c \in Chats :                \* for some chat c
        \/ Claim(c)
        \/ Write(c)
        \/ TakeOver(c)
        \/ Submit(c)

\* All behaviours: start in Init, then each step is Next or changes nothing.
Spec == Init /\ [][Next]_vars

\* The rule that must always hold: only the owner ever hands the cell in.
OnlyOwnerSubmits == ~staleSubmit
=====================================================================
