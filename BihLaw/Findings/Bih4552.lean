import BihLaw.Defeasible

/-!
# BIH-4552 (rejected): no appeal against the Ministry's decision on a foreign school certificate in Kanton Sarajevo (Pravilnik 10/25 čl. 8 st. 3) vs a party's right of appeal, excluded only by a law (FBiH Zakon o upravnom postupku čl. 11 st. 1)

Formalized in MH-3828, on the shape of BIH-1246 and the reasoning of BIH-1190.

* Rulebook (Službene novine Kantona Sarajevo 10/25, 29/26) čl. 8 st. 3: 'Rješenje je konačno u upravnom postupku i protiv njega nije
  dopuštena žalba, ali se može pokrenuti upravni spor …'. Čl. 7 st. 4 applies the ZUP to the procedure.
* ZUP (2/98, 48/99, 61/22) čl. 11 st. 1: 'Protiv rješenja donesenog u prvom stupnju stranka ima pravo žalbe. Samo zakonom može se propisati da
  u pojedinim upravnim stvarima žalba nije dopuštena, i to ako se na drugi način osigura zaštita prava i zakonitosti.'
* ZUP čl. 11 st. 2: 'Ako nema organa uprave drugog stupnja, žalba protiv prvostepenog rješenja može se izjaviti samo kad je to zakonom
  predviđeno. Tim zakonom odredit će se i organ koji će rješavati po žalbi.'

**Why there is no collision.** The decision is made by a cantonal ministry under a cantonal law (school law 27/24 čl. 9 st. 3). For such
decisions the right of appeal 'uređuje se zakonom kantona' (ZUP čl. 222 st. 2), that law names the body (čl. 222 st. 4), and the appeal goes
to the 'organ kantona određen zakonom kantona' (čl. 224 st. 1). No cantonal law read names one: not the school law (its čl. 9 st. 8 gives an
appeal to the Ministry against the school's decision on enrolment, and none from the Ministry), nor the laws on the ministries and on the
Government. So there is no body of second instance and no law that gives the appeal: čl. 11 st. 2 applies, and the rulebook states what already
follows from the ZUP. The court is open at once (ZUP čl. 222 st. 6).

**Inference.** That čl. 11 st. 2 limits st. 1 is read from their order and words; st. 2 has no 'izuzetno'. Controls: with st. 1 alone the pair
collides (`genuine_if_first_paragraph_alone`), and so it does if a cantonal law gives the appeal (`genuine_if_law_gives_appeal`).
-/

namespace BihLaw.Findings.Bih4552

open BihLaw

/-- An appeal lodged with the Ministry against a first-instance decision. -/
structure Appeal where
  /-- the decision is the Ministry's, on recognising a foreign school certificate (rulebook čl. 8 st. 2) -/
  onRecognition : Bool
  /-- the appellant is a party -/
  party : Bool
  /-- a law gives an appeal against the decision and names the body that decides it (ZUP čl. 11 st. 2, 222 st. 4) -/
  lawGivesAppeal : Bool
  deriving Repr

/-- What is done with the appeal. -/
inductive Handling where
  | decidedOnMerits
  | rejectedAsInadmissible
  deriving DecidableEq, Repr

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Rulebook čl. 8 st. 3 (quoted above). Condition: the decision is one on recognition. Compliant: the appeal is rejected as inadmissible. -/
def noAppeal : Norm Appeal Handling :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .bylaw,
        act := "Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi",
        gazette := "Službene novine Kantona Sarajevo 10/25, 29/26", article := "čl. 8 st. 3" }
    enacted := 20250314
    scope := fun a => a.onRecognition = true
    deontic := .duty fun _ h => h = .rejectedAsInadmissible }

/-- ZUP čl. 11 st. 2 (quoted above): without a body of second instance, and without a law that gives the appeal, there is none. -/
def noSecondInstance : Exception Appeal :=
  { source := zup "čl. 11 st. 2", holds := fun a => a.lawGivesAppeal = false }

/-- ZUP čl. 11 st. 1 (quoted above), standing alone. Condition: the appellant is a party. A bylaw is not the 'zakon' that may exclude the
appeal, so the rulebook is no exception. Compliant: the appeal is decided. -/
def firstParagraph : Norm Appeal Handling :=
  { source := zup "čl. 11 st. 1"
    scope := fun a => a.party = true
    deontic := .duty fun _ h => h = .decidedOnMerits }

/-- ZUP čl. 11 st. 1 with st. 2. -/
def partyMayAppeal : Norm Appeal Handling :=
  { firstParagraph with exceptions := [noSecondInstance] }

/-- The law as it stands: no law gives the appeal, and nothing collides. -/
theorem compatible (a : Appeal) (h : a.lawGivesAppeal = false) : ¬ Collide noAppeal partyMayAppeal a :=
  not_collide_of_defeated_right ⟨noSecondInstance, List.mem_cons_self .., h⟩

/-- No decision on recognition falls in a genuine conflict while no law gives the appeal. -/
theorem not_genuine (a : Appeal) (h : a.lawGivesAppeal = false) : ¬ GenuineConflictAt noAppeal partyMayAppeal a :=
  fun hg => compatible a h hg.1

/-- An applicant whose certificate the Ministry refuses to recognise. -/
def refused : Appeal := { onRecognition := true, party := true, lawGivesAppeal := false }

/-- Control, the reading not taken: st. 1 alone gives every party an appeal, and the pair collides. -/
theorem genuine_if_first_paragraph_alone : GenuineConflict noAppeal firstParagraph :=
  ⟨refused,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Handling.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if a cantonal law gave the appeal and named a body, a rulebook could not take it away. -/
theorem genuine_if_law_gives_appeal : GenuineConflict noAppeal partyMayAppeal := by
  refine ⟨{ refused with lawGivesAppeal := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, fun _ h => Handling.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  have he' : e = noSecondInstance := by simpa [partyMayAppeal] using he
  subst he'
  exact Bool.noConfusion hh

end BihLaw.Findings.Bih4552
