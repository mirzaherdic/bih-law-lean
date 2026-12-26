import BihLaw.Defeasible

/-!
# BIH-2559: insured person already registered in the unified system of Republika Srpska or the Brčko District: no personal identification number is assigned (FBiH rulebook on applications for entry in the unified system of contributions čl. 7 st. 5) vs the Tax Administration assigns one to every insured person (FBiH law on the unified system čl. 10 st. 4)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Law ("L"): Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09, 109/12, 86/15, 30/16, 96/21).

* R čl. 7 st. 5: 'LIB se ne dodjeljuje osiguranicima registrovanim u Jedinstveni sistem Republike Srpske i Brčko Distrikta, već se ažuriraju postojeće evidencije'.
* L čl. 10 st. 4: 'U postupku registracije Porezna uprava svakom osiguranom licu dodjeljuje lični identifikacioni broj. Osiguranom licu dodjeljuje se samo jedan lični
  identifikacioni broj.'
* L čl. 3 tač. 13: 'Lični identifikacioni broj je jedinstveni broj koji Porezna uprava dodjeljuje svakom osiguranom licu upisanom u Jedinstveni sistem'. Čl. 2: 'Porezna
  uprava' is the Tax Administration of the Federation, 'Jedinstveni sistem' the one kept there.

**A number of the other system is not the law's number.** 'Samo jedan' could be read as one number in the whole country. But L defines the number as the one its own Tax
Administration assigns to a person entered in its own system, so a number given elsewhere is no 'lični identifikacioni broj' of L, and one number from the Federation is still 'samo jedan'.

Modelling choices.
* Situation: the Tax Administration of the Federation enters an insured person in the unified system. Conduct: whether it assigns that person a number.
* A person who already has a number of the Federation gets no second one (L čl. 10 st. 4 second sentence): the law's duty is limited to persons without one.
* 'Republike Srpske i Brčko Distrikta' is read as either system: no one needs to be in both.
-/

namespace BihLaw.Findings.Bih2559

open BihLaw

/-- An insured person whom the Federation's Tax Administration is registering in the unified system. -/
structure Registration where
  /-- Already registered in the unified system of Republika Srpska -/
  inRS : Bool
  /-- Already registered in the unified system of the Brčko District -/
  inBrcko : Bool
  /-- The Federation's Tax Administration has already assigned this person a number -/
  hasNumber : Bool
  deriving Repr

/-- L čl. 10 st. 4 with čl. 3 tač. 13 (quoted above).

Conditions: an insured person in the course of registration (every situation here), without a number so far. Compliant: a number is assigned. -/
def numberForEveryone : Norm Registration Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 10 st. 4" }
    scope := fun s => s.hasNumber = false
    deontic := .duty fun _ assigned => assigned = true }

/-- R čl. 7 st. 5 (quoted above).

Condition: the insured person is registered in the system of Republika Srpska or of the Brčko District. Compliant: no number is assigned. -/
def noNumber : Norm Registration Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
        article := "čl. 7 st. 5" }
    scope := fun s => s.inRS = true ∨ s.inBrcko = true
    deontic := .duty fun _ assigned => assigned = false }

/-- The norms collide for every person from either system who has no number of the Federation. -/
theorem collide (s : Registration) (hn : s.hasNumber = false) (h : s.inRS = true ∨ s.inBrcko = true) : Collide noNumber numberForEveryone s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hn, fun _ ⟨hf, ht⟩ => Bool.noConfusion (hf.symm.trans ht)⟩

/-- A worker registered in the unified system of Republika Srpska. -/
def witness : Registration := { inRS := true, inBrcko := false, hasNumber := false }

/-- A worker registered in the unified system of Republika Srpska takes a job in Sarajevo and is entered in the Federation's system for the first time. The law has the Tax
Administration assign a number, the rulebook forbids it. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict noNumber numberForEveryone :=
  ⟨witness, collide witness rfl (Or.inl rfl), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply; it does not reconcile the two. -/
theorem law_prevails (s : Registration) (ha : numberForEveryone.applies s) (hb : noNumber.applies s) : Prevails numberForEveryone noNumber s :=
  (superior_beats_posterior (a := numberForEveryone) (b := noNumber) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- Control: a person who already has a number of the Federation gets no second one under either. -/
theorem no_collision_with_number (s : Registration) (h : s.hasNumber = true) : ¬ Collide noNumber numberForEveryone s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih2559
