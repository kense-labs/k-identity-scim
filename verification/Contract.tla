---- MODULE Contract ----
\* sync: 239c451e364d41044eddc6c5e8cdac6b686b43c7
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@239c451
\* anchor accepted: verification/model.k:5@239c451
\* anchor post: verification/model.k:5@239c451
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,13,14}
Observed == {1,2,13,14}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@239c451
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
