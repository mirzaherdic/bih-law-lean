import BihLaw.Defeasible

/-!
# BIH-2290 (rejected): votes for a vital interest: a majority of all judges (FBiH law on proceedings before the Constitutional Court čl. 28 st. 1) vs two judges (Ustav Federacije čl. IV.A.18 st. 8, Amendment CXVIII)

Formalized in MH-1736. "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* ZPUS čl. 28 st. 1 (6/95): 'Уставни суд одлучује већином гласова свих судија Уставног суда.' The Court has nine judges (Ustav čl. IV.C.9).
* ZPUS čl. 42 st. 1 (37/03): the Council 'је надлежно за одлучивање о питањима виталног интереса конститутивних народа према процедури утврђеној
  овим законом'. St. 2: it has seven members.
* ZPUS čl. 42a st. 1 (37/03): 'Поступак утврђивања постојања виталних интереса једног од конститутивних народа у складу са Амандманом XL на
  Устав, покреће се на основу обавијести …'. Čl. 42b st. 2, cantonal acts: 'Вијеће поступа на начин предвиђен Амандманом XL на Устав.'
* Amendment XL (čl. IV.A.18a) items 5 and 6 gave the Council's majorities: two thirds on admissibility, 'glas najmanje dvojice sudija' for the vital
  interest. Amendments CXVIII and CXIX (79/22) moved them to čl. IV.A.18; st. 8: 'Potreban je glas najmanje dvoje sudija da bi Sud odlučio da
  se radi o vitalnom interesu.'

**Why nothing collides.** Two grounds, each enough:
1. The procedure 'laid down by this law' for the Council is chapter V, and čl. 42a describes the establishing of a vital interest as one 'u skladu
   sa Amandmanom XL': the words qualify the procedure itself, not only its start. The law so refers to the Constitution's own voting rule, a special
   rule beside the general one of čl. 28 (`not_genuine`). The reference reads on to the text that replaced Amendment XL.
2. Čl. 28 speaks of the Constitutional Court and 'all judges of the Constitutional Court'. The Council, brought in eight years later under a name of
   its own ('у даљем тексту: Вијеће'), has seven members and is not that body (`not_genuine_if_full_court_only`).
Both are readings of the words, not a priority clause. The reading not taken, čl. 28 for the Council too with čl. 42a on the start of the procedure
only, would collide (`genuine_if_general_rule_governs_council`), also with a majority counted within the Council
(`genuine_if_majority_of_council`).
-/

namespace BihLaw.Findings.Bih2290

/-- A vote on the merits. -/
structure Vote where
  /-- The Council votes, not the full Court. -/
  council : Bool
  /-- The question is whether an act of the Parliament of the Federation concerns a vital interest. -/
  vitalInterest : Bool
  /-- Votes for the claim. -/
  votesFor : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- ZPUS čl. 28 st. 1 as a rule for every vote before the Court, the Council's included, with `majority` the votes it asks for. The conduct is
whether the claim is found to be established. -/
def generalRule (majority : Nat) : Norm Vote Bool :=
  { source := lawSource "čl. 28 st. 1"
    scope := fun _ => True
    deontic := .duty fun s found => found = true ↔ majority ≤ s.votesFor }

/-- ZPUS čl. 28 st. 1 (five of nine) with the special procedure of čl. 42a st. 1 taken out of it. -/
def lawNorm : Norm Vote Bool :=
  { generalRule 5 with
    exceptions := [{ source := lawSource "čl. 42a st. 1", holds := fun s => s.council = true ∧ s.vitalInterest = true }] }

/-- Amendment CXVIII, čl. IV.A.18 st. 8 (quoted above), with st. 7: the Council votes on the merits of a vital interest. Compliant: it is found
exactly when at least two judges vote for it. -/
def constitutionNorm : Norm Vote Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)", article := "Amandman CXVIII" }
    enacted := 20221005
    scope := fun s => s.council = true ∧ s.vitalInterest = true
    deontic := .duty fun s found => found = true ↔ 2 ≤ s.votesFor }

/-- In every vote the Constitution's rule governs, čl. 42a takes the case out of čl. 28: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict lawNorm constitutionNorm :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

/-- Čl. 28 read as its words stand, for the full Court only. -/
def fullCourtRule : Norm Vote Bool := { generalRule 5 with scope := fun s => s.council = false }

/-- On that reading, without any use of čl. 42a, no vote falls under both. -/
theorem not_genuine_if_full_court_only : ¬ GenuineConflict fullCourtRule constitutionNorm :=
  fun ⟨_, h, _⟩ => Bool.noConfusion (h.1.1.symm.trans h.2.1.1.1)

/-- Two of the seven members vote for the vital interest. -/
def witness : Vote := { council := true, vitalInterest := true, votesFor := 2 }

theorem genuine_of_majority {m : Nat} (hm : 2 < m) : GenuineConflict (generalRule m) constitutionNorm :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Nat.not_le_of_lt hm (h.1.1 (h.2.2 (Nat.le_refl 2)))⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- Control, the reading not taken: čl. 28 governs the Council, five votes of nine. -/
theorem genuine_if_general_rule_governs_council : GenuineConflict (generalRule 5) constitutionNorm :=
  genuine_of_majority (by decide)

/-- Control: the same with a majority of the seven members, four votes. -/
theorem genuine_if_majority_of_council : GenuineConflict (generalRule 4) constitutionNorm :=
  genuine_of_majority (by decide)

end BihLaw.Findings.Bih2290
