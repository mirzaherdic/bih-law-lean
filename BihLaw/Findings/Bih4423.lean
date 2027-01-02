import BihLaw.Defeasible

/-!
# BIH-4423: maintenance aid in Kanton 10 for a person fit for work but kept from working: the commission's finding of unfitness is a required document (instruction čl. 3 st. 1 tač. 7) vs the right does not depend on unfitness (law čl. 19, 28; FBiH law čl. 22, 23)

Formalized in MH-3759. Cantonal law 5/98, 6/23; instruction 3/21, 8/21; FBiH law 36/99 to 16/23 (amendments applied in `corpus/`).

Law:
* čl. 19 st. 1: 'Pravo na pomoć za uzdržavanje može ostvariti samac, član obitelji ili obitelj na način i pod uvijetima propisanim ovim i Federalnim Zakonom
  i to ako nemaju sredstava za uzdržavanje u visini utvrđenoj u članku 20. ovoga Zakona, a nisu ih u mogućnosti ostvariti svojim radom ili prihodom od
  imovine ili na drugi način.' Čl. 15 st. 1: citizens of BiH residing in the canton before the request.
* čl. 25 to 27 and 32: no right for who can maintain themselves (by property, or by work, also after refusing a job), does not claim maintenance from a
  relative bound to it, can secure it otherwise, or has sold or given away property.
* čl. 28: 'Odredbe iz članka 27. ovoga Zakona ne odnose se na: … osobu koja u obitelji čuva invalidnu ili teško oboljelu osobu, ukoliko je utvrđeno da je
  istoj potrebna tuđa pomoć i njega.'
* čl. 30: completely unfit are men over 65 and women over 60, children under 15, and persons whose unfitness is established under the pension rules.
* čl. 171 st. 1: 'Ako je u postupku … potrebno ocijeniti radnu sposobnost … centar za socijalnu skrb zatražit će nalaz i mišljenje tijela vještačenja.'

FBiH law: čl. 22 st. 1 tač. 1 'da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad'; čl. 23 lists both, tač. 7 the person who cares in the
family for a gravely ill one; čl. 24 st. 1 asks a medical commission only about tač. 1 (complete unfitness).

Instruction čl. 3 st. 1: 'Za ostvarivanje prava na pomoć za uzdržavanje potrebna je sljedeća dokumentacija: … 7) dokaz o nesposobnosti za rad za osobe mlađe
od 65 godina (muškarac) i 60 godina (žena), (rješenje, nalaz i mišljenje o nesposobnosti mjerodavnog povjerenstva)'.

**Reading of item 7 (`Item7`).** Taken: `literal`, of every applicant under the age, because the item names its own group. No words decide against two others:
* `ifClaimed`: only of who claims on the ground of unfitness, as item 8 (regular schooling) can only be meant for pupils, and as item 3 expects applicants
  registered as unemployed. Then nothing collides (`no_collision_if_only_when_claimed`).
* `wide`: 'nesposobnost' also covers being kept from working, and a proof of that will do. Then nothing collides (`no_collision_if_read_widely`); the brackets,
  which ask for the commission's finding of unfitness, speak against it.

Modelling choices.
* What the law allows is the grant on a file that proves the ground claimed: the finding for unfitness, a proof of the obstacle for who is kept from working.
* The bars of čl. 25, 26 and 32 and the lack of means are one field each; they are the same for both norms and the witness meets none.
-/

namespace BihLaw.Findings.Bih4423

open BihLaw

/-- An applicant for maintenance aid. -/
structure Situation where
  woman : Bool
  age : Nat
  /-- čl. 15 st. 1 -/
  citizenResident : Bool
  /-- čl. 19 with čl. 20: no means up to the base -/
  lacksMeans : Bool
  /-- čl. 19: cannot earn them by own work, by property or otherwise -/
  cannotEarn : Bool
  /-- FBiH čl. 22 st. 1 tač. 3, law čl. 25: no relative bound to maintain, or none able to -/
  noMaintainer : Bool
  /-- čl. 25, 26, 32: property to sell or let, maintenance on another ground, property sold or given away -/
  barredByProperty : Bool
  /-- čl. 27: refused a job, or has a chance of passing work -/
  refusedWork : Bool
  /-- čl. 30, FBiH čl. 23 tač. 1: unfit for work -/
  unfit : Bool
  /-- čl. 28, FBiH čl. 23 tač. 7: cares in the family for a disabled or gravely ill person whose need of care is established -/
  carer : Bool
  /-- FBiH čl. 23 tač. 3, 4: pregnancy, childbirth, care of a child under one -/
  motherOrInfant : Bool
  /-- čl. 28, FBiH čl. 23 tač. 5, 6: a child or pupil, or a person with permanent impairments -/
  pupilOrImpaired : Bool

/-- What the centre decides, and on which documents. -/
structure Conduct where
  granted : Bool
  /-- a commission's finding that the applicant is unfit for work is in the file -/
  unfitnessFinding : Bool
  /-- a proof of what keeps the applicant from working is in the file -/
  obstacleProof : Bool

/-- Instruction item 7: 'osobe mlađe od 65 godina (muškarac) i 60 godina (žena)'. -/
def BelowAge (s : Situation) : Prop := s.age < if s.woman = true then 60 else 65

/-- FBiH čl. 23 tač. 3 to 7: kept from working, without being unfit. -/
def Prevented (s : Situation) : Prop := s.carer = true ∨ s.motherOrInfant = true ∨ s.pupilOrImpaired = true

/-- Law čl. 28: the groups to whom the rule on refused work does not apply. -/
def FreedByArt28 (s : Situation) : Prop := s.unfit = true ∨ s.carer = true ∨ s.pupilOrImpaired = true

def law (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def instruction (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Naputak za primjenu Zakona o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 3/21, 8/21", article }

/-- Law čl. 19 with čl. 15, 25 to 28, 30, 32 and 171, and the federal conditions it takes in (FBiH čl. 22, 23), all quoted above. -/
def rightToAid : Norm Situation Conduct :=
  { source := law "čl. 19, 28", enacted := 19980405
    scope := fun s => s.citizenResident = true ∧ s.lacksMeans = true ∧ s.cannotEarn = true ∧ s.noMaintainer = true ∧
      s.barredByProperty = false ∧ (s.refusedWork = false ∨ FreedByArt28 s) ∧ (s.unfit = true ∨ ¬ BelowAge s ∨ Prevented s)
    deontic := .permission fun s c => c.granted = true ∧
      (c.unfitnessFinding = true ∨ ¬ BelowAge s ∨ (Prevented s ∧ c.obstacleProof = true)) }

/-- How item 7 is read (see the top of the file). -/
inductive Item7 where
  | literal
  | ifClaimed
  | wide

/-- Instruction čl. 3 st. 1 tač. 7 (quoted above). Condition: an applicant under the age. No grant without the document. -/
def item7 (r : Item7) : Norm Situation Conduct :=
  { source := instruction "čl. 3 st. 1 tač. 7", enacted := 20210430
    scope := BelowAge
    deontic := .duty fun s c => c.granted = true → match r with
      | .literal => c.unfitnessFinding = true
      | .ifClaimed => Prevented s ∨ c.unfitnessFinding = true
      | .wide => c.unfitnessFinding = true ∨ c.obstacleProof = true }

/-- A healthy man of 45 without income who cares at home for his gravely ill wife; nobody can maintain them. -/
def husband : Situation :=
  { woman := false, age := 45, citizenResident := true, lacksMeans := true, cannotEarn := true, noMaintainer := true, barredByProperty := false
    refusedWork := false, unfit := false, carer := true, motherOrInfant := false, pupilOrImpaired := false }

/-- The aid is granted on the proof that his wife needs care; no commission has found him unfit. -/
def grantToCarer : Conduct := { granted := true, unfitnessFinding := false, obstacleProof := true }

theorem right_applies : rightToAid.applies husband :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl, Or.inr (Or.inr (Or.inl rfl))⟩

theorem item7_applies (r : Item7) : (item7 r).applies husband :=
  Norm.applies_of_no_exceptions rfl (by show (45 : Nat) < 65; decide)

/-- The husband cannot earn because he cares for his wife; the law gives him the aid as a person kept from working. He is under 65, so the instruction asks for a
commission's finding that he is unfit, which he is not. A bylaw against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict rightToAid (item7 .literal) :=
  ⟨husband, ⟨right_applies, item7_applies _, grantToCarer,
      ⟨rfl, Or.inr (Or.inr ⟨Or.inl rfl, rfl⟩)⟩, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_rank_ne (by show Rank.law ≠ Rank.bylaw; decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails rightToAid (item7 .literal) husband :=
  (superior_beats_posterior (a := rightToAid) (b := item7 .literal) (s := husband) rfl (by show Rank.Above .law .bylaw; decide) (fun h => h) (fun h => h) right_applies (item7_applies _)).2

/-- Under the instruction the husband is shut out: if commissions find unfit only who is unfit, nothing that keeps to item 7 grants him the aid. -/
theorem shut_out (c : Conduct) (honest : c.unfitnessFinding = true → husband.unfit = true)
    (h : c.granted = true → c.unfitnessFinding = true) : c.granted = false := by
  cases hg : c.granted with
  | false => rfl
  | true => exact Bool.noConfusion (honest (h hg))

/-! ## Controls -/

/-- If item 7 is asked only of who claims as unfit for work, nothing collides. -/
theorem no_collision_if_only_when_claimed (s : Situation) : ¬ Collide rightToAid (item7 .ifClaimed) s := by
  intro ⟨_, hb, c, ⟨_, hc⟩, hn⟩
  refine hn fun _ => ?_
  rcases hc with h | h | h
  · exact Or.inr h
  · exact absurd hb.1 h
  · exact Or.inl h.1

/-- If 'nesposobnost' also covers being kept from working, nothing collides. -/
theorem no_collision_if_read_widely (s : Situation) : ¬ Collide rightToAid (item7 .wide) s := by
  intro ⟨_, hb, c, ⟨_, hc⟩, hn⟩
  refine hn fun _ => ?_
  rcases hc with h | h | h
  · exact Or.inl h
  · exact absurd hb.1 h
  · exact Or.inr h.2

end BihLaw.Findings.Bih4423
