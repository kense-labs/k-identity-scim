---- MODULE Contract ----
\* sync: a51b1ebffc5c9785fd23a19326326f19a4c79e3c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@a51b1eb
\* anchor accepted: verification/model.k:5@a51b1eb
\* anchor post: verification/model.k:5@a51b1eb
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,13,14}
Observed == {1,2,13,14}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@a51b1eb
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
