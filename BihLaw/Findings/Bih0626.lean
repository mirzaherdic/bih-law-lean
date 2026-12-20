import BihLaw.Defects

/-!
# BIH-0626: the offence of a natural person that fells "suprotno odredbama člana 6. stav 7.", since 26/10 the appeal paragraph

Federacija BiH, Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; 83/09 with 26/10,
38/10 and 60/11 applied in `corpus/`, no official consolidated text; 33/10 not found and not applied), čl. 56 tač. 3,
original 83/09 text no amending decree changed: "Novčanom kaznom u iznosu od 200 - 1.500 KM kaznit će se za prekršaj
fizičko lice ako: … 3. vrši sječu šume suprotno odredbama člana 6. stav 7.;". Formalized in MH-713.

26/10 čl. 2 inserted a new st. 3 in čl. 6 and renumbered its paragraphs ("Dosadašnji st. 3., 4., 5., 6. i 7. postaju
st. 4., 5., 6., 7. i 8."); the penalty provisions were not changed. Čl. 6 st. 7 is now the appeal: "Protiv rješenja iz
stava 4. ovog člana može se izjaviti žalba Federalnom ministarstvu u roku od osam dana od dana prijema istog." The
felling rule tač. 3 named in 83/09 is now st. 8: "Stabla u šumi mogu se sjeći tek poslije izvršene doznake, izrade
projekta za izvođenje i obavještavanja kantonalne uprave i jedinice lokalne samouprave na čijem se području vrši
sječa."

Modelling choices.
* A situation is a felling in a forest: who fells, and the facts the paragraphs of čl. 6 that rule on felling ask
  about: st. 4 ("Doznaka i sječa stabala ne može se vršiti u šumama za koje imovinsko-pravni odnosi nisu riješeni,
  granice utvrđene i na terenu vidno i na propisani način obilježene.") and st. 8 (marking, execution project, notice to
  the cantonal administration and the municipality).
* 'suprotno odredbama člana 6. stav N.' holds of a felling when paragraph N has a rule the felling breaches
  (`Breaches`). St. 7 gives a right of appeal against a decision; it addresses no one's felling and states no duty or
  ban, so no felling breaches it. Whether an appeal stops the execution of a decision is a matter of the
  administrative-procedure law, not of st. 7, so a felling while an appeal is pending is not contrary to st. 7 either
  (and st. 7 names no decision that exists, BIH-0624).
* Tač. 2 of the same article ("vrši sječu bez prethodno izdatog rješenja i doznake (član 6. stav 4.)") states its
  conduct in words, so its stale reference does not empty it; it is not this finding.
* The rule's conditions: the actor is a natural person, the act is a felling of forest, and it is contrary to the
  paragraph cited. Its consequence (the fine) is the conduct.
* The Uredba applied from 31. 12. 2009 until six months after judgment U-28/10 (34/11 of 6. 6. 2011); čl. 6 has been
  renumbered since 26/10. A dead rule holds on every day of that window alike, so the norm is not dated.
-/

namespace BihLaw.Findings.Bih0626

open BihLaw

/-- The paragraphs of čl. 6 (as renumbered by 26/10 čl. 2) that tač. 3 could cite. -/
inductive Paragraph where
  /-- st. 4: no marking or felling where property relations or boundaries are not settled -/
  | st4
  /-- st. 7: the appeal against a decision, the paragraph tač. 3 cites -/
  | st7
  /-- st. 8: felling only after marking, the execution project and notice, as a control -/
  | st8
  deriving DecidableEq

/-- Who fells. -/
inductive Actor where
  | forestUser
  | otherLegalPerson
  | naturalPerson
  deriving DecidableEq

/-- A felling of forest, with the facts čl. 6 st. 4 and st. 8 ask about. -/
structure Situation where
  actor : Actor
  /-- The property relations of the forest are resolved and its boundaries fixed and visibly marked (st. 4). -/
  settled : Bool
  /-- The trees were marked (doznaka) before the felling (st. 8). -/
  marked : Bool
  /-- An execution project was drawn up (st. 8). -/
  project : Bool
  /-- The cantonal administration and the local self-government unit were notified (st. 8). -/
  notified : Bool

/-- Whether a felling is contrary to the paragraph: the paragraph has a rule the felling breaches. -/
def Breaches : Paragraph → Situation → Prop
  | .st4, s => s.settled = false
  | .st7, _ => False
  | .st8, s => s.marked = false ∨ s.project = false ∨ s.notified = false

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11",
    article }

/-- čl. 56 tač. 3 (quoted above), with the paragraph of čl. 6 it cites as a parameter: `offence .st7` is the rule as
written.

Conditions encoded: the actor is a natural person ("fizičko lice"); the act is a felling of forest ("vrši sječu
šume"; every situation is one); the felling is contrary to the cited paragraph ("suprotno odredbama člana 6. stav 7.").
No exception is written elsewhere. Conduct: whether the person is fined ("kaznit će se"). -/
def offence (ref : Paragraph) : Norm Situation Bool :=
  { source := src "čl. 56 tač. 3",
    enacted := 20091231,
    scope := fun s => s.actor = .naturalPerson ∧ Breaches ref s,
    deontic := .duty fun _ fined => fined = true }

/-- No felling is contrary to čl. 6 st. 7, so the conditions of tač. 3 hold in no situation. -/
theorem defect : DeadRule (offence .st7) := by
  intro _ ⟨_, hb⟩
  exact hb

/-- Control: read with "stav 8." (the paragraph tač. 3 named as st. 7 before 26/10 renumbered it), the rule is live:
a natural person who fells before the trees are marked. -/
theorem repaired_live : ¬ DeadRule (offence .st8) :=
  not_deadRule_of_scope (s := ⟨.naturalPerson, true, false, true, true⟩) ⟨rfl, .inl rfl⟩

end BihLaw.Findings.Bih0626
