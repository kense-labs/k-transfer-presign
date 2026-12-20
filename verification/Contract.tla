---- MODULE Contract ----
\* sync: a2c63348f73eb03a5e8065c1988564a5d872ed90
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@a2c6334
\* anchor accepted: verification/model.k:5@a2c6334
\* anchor post: verification/model.k:5@a2c6334
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,5,7,13,15,17}
Observed == {3,5,7,13,15,17}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@a2c6334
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
