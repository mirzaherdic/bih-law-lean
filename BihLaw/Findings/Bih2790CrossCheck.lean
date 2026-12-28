import BihLaw.Defeasible

/-!
# BIH-2790, cross-check (MH-2735)

An owner in Unsko-sanski kanton refuses to receive a document in a procedure under the weapons law. The cantonal law serves it by
the police notice board, effective after 15 days (čl. 5 st. 2 and 3); the FBiH Zakon o upravnom postupku has it left at the home
or workplace or fixed to the door, effective at once (čl. 93).

Written from the claim and the articles only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2790CrossCheck

structure Situation where
  /-- The procedure is under the cantonal weapons law, before the police administration (čl. 5 st. 1 and 2): an administrative
  matter in which a cantonal body decides (ZUP čl. 1 st. 1). -/
  weaponsProcedure : Bool
  /-- 'vlasnik oružja': a person with a document for the weapon (cantonal law čl. 2 d 1). -/
  weaponOwner : Bool
  /-- The addressee refuses to receive the document. -/
  refuses : Bool
  /-- 'bez zakonskog razloga' (ZUP čl. 93 st. 1). -/
  legalReasonToRefuse : Bool
  /-- A special federal law governs service in this matter (ZUP čl. 2 and 3). -/
  specialFederalLaw : Bool
  /-- The day of the refusal. -/
  refusalDay : Nat

/-- How the document is served after the refusal, and the day from which service counts. -/
structure Conduct where
  /-- Days after the refusal on which it is put on the notice board, if it is. The refusal is what sends it there, so it is not
  put there earlier. -/
  boardAfter : Option Nat
  /-- The server leaves it at the home or workplace, or fixes it to the door, on refusal. -/
  leftOrFixed : Bool
  /-- The day on which service is deemed made. There is one: the time limit for the appeal runs from it. -/
  deemedServed : Nat

/-- Čl. 5 st. 2: 'U slučajevima kada vlasnik oružja … odbija prijem pismena …, dostavljanje pismena vrši se putem oglasne ploče
nadležne organizacione jedinice Uprave policije'; st. 3: 'Dostavljanje se smatra izvršenim poslije isteka 15 dana od dana
stavljanja pismena na oglasnu ploču.' (St. 1 sends to the ZUP only for matters this law does not regulate.) -/
def cantonal : Norm Situation Conduct where
  source := ⟨.canton "Unsko-sanski", .law, "Zakon o oružju i municiji Unsko-sanskog kantona",
    "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", "čl. 5 st. 2 i 3"⟩
  scope := fun s => s.weaponsProcedure = true ∧ s.weaponOwner = true ∧ s.refuses = true
  deontic := .duty fun s c => ∃ d, c.boardAfter = some d ∧ s.refusalDay + d + 15 ≤ c.deemedServed

/-- ZUP čl. 2 ('mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije') and čl. 3: only a federal law may depart from
it. A canton may only add rules that conform to it (čl. 1 st. 2). -/
def specialFederal : Exception Situation where
  source := ⟨.fbih, .law, "Zakon o upravnom postupku", "Službene novine Federacije BiH 2/98, 48/99, 61/22", "čl. 2"⟩
  holds := fun s => s.specialFederalLaw = true

/-- ZUP čl. 93 st. 1: 'Ako osoba kojoj je pismeno upućeno … bez zakonskog razloga odbije da primi pismeno, … dostavljač će pismeno
ostaviti u stanu ili na radnom mjestu … ili će pismeno pribiti na vrata stana ili prostorije gdje je zaposlena'; st. 2: the server
notes the date, hour and reason, 'i time se smatra da je dostavljanje izvršeno'. -/
def federal : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o upravnom postupku", "Službene novine Federacije BiH 2/98, 48/99, 61/22", "čl. 93 st. 1 i 2"⟩
  scope := fun s => s.weaponsProcedure = true ∧ s.refuses = true ∧ s.legalReasonToRefuse = false
  exceptions := [specialFederal]
  deontic := .duty fun s c => c.leftOrFixed = true ∧ c.deemedServed = s.refusalDay

/-- The owner of a registered pistol refuses, without a reason, the decision that takes it away. -/
def witness : Situation := ⟨true, true, true, false, false, 100⟩

/-- The body may both leave the document and put it on the board, but it is served either on the day of the refusal or at least 15
days later. Two legal orders, and the only clause (ZUP čl. 2) opens to federal laws alone. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal]) (by simp [cantonal]) (by simp [federal])⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, witness])
  · constructor
    · simp [federal, witness]
    · intro e he
      simp only [federal, List.mem_singleton] at he
      subst he
      simp [specialFederal, witness]
  · intro c ⟨⟨d, _, h1⟩, _, h2⟩
    omega

/-- Control, the reading not taken: any special law, a cantonal one too, may depart from the ZUP. Then nothing collides. -/
theorem no_conflict_if_canton_may_depart :
    ¬ GenuineConflict cantonal { federal with exceptions := [specialFederal, ⟨cantonal.source, cantonal.scope⟩] } := by
  intro ⟨_, h⟩
  exact h.1.2.1.2 ⟨cantonal.source, cantonal.scope⟩ (by simp) h.1.1.1

end BihLaw.Findings.Bih2790CrossCheck
