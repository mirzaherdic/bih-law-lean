import BihLaw.Defeasible

/-!
# BIH-4318: a child placed in a home at the parent's own cost, Posavina Canton

FBiH Zakon o materijalnoj podršci porodicama s djecom (52/22, 58/24):

* čl. 17 st. 1: 'Pravo na novčanu pomoć nezaposlenoj porodilji … ostvaruje porodilja koja nije u radnom odnosu, a radi porođaja i njege svakog rođenog
  djeteta'. Čl. 18: on the record of the employment service, in regular schooling, or not recorded as employed. Čl. 9 st. 1: citizen with residence in the Federation.
* čl. 20 st. 4: 'traje dok postoje uslovi za ostvarivanje prava, a najduže 12 mjeseci od dana rođenja djeteta.'
* čl. 21: the right ends 'a) zasnivanjem radnog odnosa; b) smrću djeteta; c) na lični zahtjev porodilje; d) prestankom ili oduzimanjem roditeljskog
  staranja; e) smještajem djeteta u hraniteljsku porodicu ili ustanovu socijalne zaštite, ukoliko se troškovi smještaja djelimično ili u potpunosti
  obezbjeđuju iz budžetskih sredstava; f) prestankom uslova utvrđenog članom 18.'

Posavina Canton, Zakon o zaštiti obitelji s djecom (9/26), čl. 36: 'Pravo na porodiljnu naknadu nezaposlenoj majci prestaje: … e) smještajem djeteta u
udomiteljsku obitelj ili ustanovu socijalne skrbi.' No word on who pays. Beneficiaries: čl. 32 (citizenship, two years of residence), 33.

**The case is real.** Cantonal Zakon o socijalnoj zaštiti čl. 64 st. 3: 'Troškove smještaja izvan vlastite obitelji plaća korisnik, roditelj, …'.

**The reading.** The cantonal benefit is the federal aid as the canton pays it: the same persons, the same 55 %, 60 days and 12 months (federal čl. 17 to 20;
cantonal čl. 32 to 35); the cantons pay the federal aid (čl. 29 st. 2) and had to align their rules with the law (čl. 45). An inference: if the cantonal benefit
were a further right of čl. 10 st. 3 beside the federal aid, both could be honoured (`no_collision_if_additional`).

**Priority.** Two legal orders, no clause by which the federal law yields.
-/

namespace BihLaw.Findings.Bih4318

open BihLaw

/-- An unemployed mother who receives the benefit in Posavina Canton. -/
structure Mother where
  /-- Citizen of BiH with residence in the Federation (federal čl. 9 st. 1). -/
  citizenResident : Bool
  /-- Two years of uninterrupted residence in the canton (cantonal čl. 32 st. 1 b). -/
  twoYearsInCanton : Bool
  /-- Gave birth and is not employed, as čl. 18 (federal) and čl. 33 (cantonal) ask. -/
  unemployed : Bool
  /-- Full months since the birth. -/
  monthsSinceBirth : Nat
  childAlive : Bool
  /-- She asked for the benefit to end. -/
  askedToEnd : Bool
  /-- Parental care has ended or was taken away. -/
  careLost : Bool
  /-- The child is placed in a foster family or a home of social protection. -/
  placed : Bool
  /-- A public budget bears the cost of the placement, in part or in full. -/
  budgetPays : Bool

/-- What the centre for social work does for the coming month. -/
structure Payment where
  /-- The monthly amount is paid on. -/
  paid : Bool
  /-- It is paid as an aid of the federal law beside the cantonal benefit. -/
  besideCantonal : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Posavske 9/26", article := article }

/-- Čl. 17, 18, 9 st. 1 and 20 st. 4: the mother has the aid while the conditions last, for twelve months at most. The grounds of čl. 21 are its exceptions. -/
def aid : Norm Mother Payment :=
  { source := federal "čl. 17 st. 1, čl. 18, čl. 20 st. 4, čl. 21"
    scope := fun s => s.citizenResident = true ∧ s.unemployed = true ∧ s.monthsSinceBirth < 12
    exceptions :=
      [ { source := federal "čl. 21 tač. b", holds := fun s => s.childAlive = false },
        { source := federal "čl. 21 tač. c", holds := fun s => s.askedToEnd = true },
        { source := federal "čl. 21 tač. d", holds := fun s => s.careLost = true },
        { source := federal "čl. 21 tač. e", holds := fun s => s.placed = true ∧ s.budgetPays = true } ]
    deontic := .permission fun _ p => p.paid = true }

/-- Čl. 36 tač. e with čl. 32 and 33: the right of a beneficiary ends with the placement, so the centre pays nothing more. -/
def ending : Norm Mother Payment :=
  { source := cantonal "čl. 36 tač. e"
    scope := fun s => s.citizenResident = true ∧ s.twoYearsInCanton = true ∧ s.unemployed = true ∧ s.placed = true
    deontic := .duty fun _ p => p.paid = false }

/-- Witness: an unemployed citizen with two years in the canton; her child of four months is in a home for some weeks and she pays the whole price. -/
def witness : Mother :=
  { citizenResident := true, twoYearsInCanton := true, unemployed := true, monthsSinceBirth := 4, childAlive := true
    askedToEnd := false, careLost := false, placed := true, budgetPays := false }

theorem aid_applies : aid.applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [aid, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with h | h | h | h <;> subst h <;> simp [witness]

/-- No ground of federal čl. 21 is met, since no budget pays, and the aid goes on; cantonal čl. 36 tač. e ends it with the placement alone. -/
theorem conflict : GenuineConflict aid ending :=
  ⟨witness, ⟨aid_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨true, false⟩, rfl, by simp⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where a budget bears any part of the cost, both laws end the right. -/
theorem no_collision_if_budget_pays (s : Mother) (h : s.budgetPays = true) : ¬ Collide aid ending s := by
  intro hc
  exact hc.1.2 { source := federal "čl. 21 tač. e", holds := fun s => s.placed = true ∧ s.budgetPays = true }
    (by simp [aid]) ⟨hc.2.1.1.2.2.2, h⟩

/-- The two laws if the cantonal benefit is a further right beside the federal aid. -/
def aidBeside : Norm Mother Payment := { aid with deontic := .permission fun _ p => p.paid = true ∧ p.besideCantonal = true }

def endingOfOwn : Norm Mother Payment := { ending with deontic := .duty fun _ p => p.paid = true → p.besideCantonal = true }

/-- Control: on that reading the federal aid goes on and only the cantonal benefit ends. -/
theorem no_collision_if_additional (s : Mother) : ¬ Collide aidBeside endingOfOwn s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun _ => hp.2

end BihLaw.Findings.Bih4318
