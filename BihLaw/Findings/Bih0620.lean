import BihLaw.Findings.Bih0619

/-!
# BIH-0620: arrears of the charge for the generally beneficial functions of forests: the canton where the revenue was earned (Uredba o šumama čl. 48 st. 2) against the canton of the payer's seat (payment rulebook tač. 5.8.3) — rejected on temporal scope

**The Uredba.** Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; `corpus/`, MH-699;
čl. 48 is 83/09's, unchanged). Čl. 48 st. 1: "Naknadu za općekorisne funkcije šuma plaćaju sva pravna lica koja su
registrovana za obavljanje djelatnosti na teritoriji Federacije kao i djelovi pravnih lica čije je sjedište van
Federacije, a obavljaju djelatnost na teritoriji Federacije, u visini od 0,07 % ukupno ostvarenog prihoda." St. 2:
"Naknada iz stava 1. ovog člana uplaćuje se tromjesečno i po završnom godišnjem računovodstvenom izvještaju prema mjestu
ostvarenog prihoda u omjeru od 20 % na posebni račun Budžeta Federacije BiH i 80 % u korist posebnog računa kantona na
čijem području je prihod ostvaren. Uplata naknade za općekorisne funkcije šuma vrši se u skladu sa propisima Federalnog
ministarstva finansija." St. 3: "Od obaveze plaćanja naknade iz stava 1. ovog člana izuzimaju se: korisnici državnih
šuma, javne institucije, humanitarne organizacije, udruženja i fondacije izuzev onih koji obavljaju djelatnost radi
sticanja dobiti."

**The rulebook.** Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine
(54/20 … 84/26, `corpus/`, MH-688, MH-691). Tač. 5.8.1 (the arrears "koje su se obračunavale u skladu sa Zakonom o šumama
… i Uredbom o šumama"), tač. 5.8.2 rbr. 1: "Naknada za opće korisne funkcije šuma 722451", tač. 5.8.3: "Prihod iz tačke
5.8.2. rbr. 1. ovog pravilnika uplaćuje se: 20% iznosa na račun budžeta Federacije i 80% iznosa na račun budžeta kantona
prema sjedištu obveznika."

**The collision, read without dates** (`collide`). A legal person seated in one canton that earned its revenue in
another pays the arrears of the charge: the Uredba sends the 80% to the canton where the revenue was earned, the
rulebook to the canton of the seat. The 20/80 shares agree; only the canton differs.

**Why it is no conflict** (`not_genuine`): the same dates as BIH-0619 (`BihLaw.Findings.Bih0619`, whose module doc
gives them in full). Both norms say how the charge "uplaćuje se", so the day of the payment places it. The Uredba
applied from 31. 12. 2009 to 6. 12. 2011 at the latest (čl. 62; the Constitutional Court's judgment U-28/10, 34/11 of
6. 6. 2011, point 2: "U ostavljenom periodu može se primjenjivati Uredba o šumama"), and no clause keeps it for later
payments (its čl. 60 keeps the Zakon o šumama, not itself; the rulebook names it only for how the arrears "su se
obračunavale", tač. 5.8.1, and keeps an old act's split only where it says so, tač. 5.8.8 for the charges of the law,
rbr. 10 to 15, not rbr. 1). The rulebook applies from 8. 8. 2020 at the earliest. No payment is governed by both.
A further sign that the Uredba did not mean its account rule to bind the Ministry of Finance's payment rules: čl. 48 st.
2 itself says "Uplata naknade … vrši se u skladu sa propisima Federalnog ministarstva finansija". It is not relied on:
it is a referral for the manner of payment while the Uredba applied, not a clause that yields its destination.

Modelling choices.
* **Cantons** are numbered 1 to 10 (`Nat`); the conduct is the canton whose budget receives the 80% (the Federation's
  20% agrees in both and is left out). A payer that earned its revenue in several cantons is not modelled: the witness
  earned it in one.
* **The payer** is a legal person registered for an activity in the Federation, or a part of a legal person seated
  outside it that carries on an activity there (čl. 48 st. 1, one field each); the exemptions of čl. 48 st. 3 are an
  `Exception`. The rulebook's 'prema sjedištu obveznika' takes the payer's seat in a canton (`seatCanton`).
* **Priority data**: as in BIH-0619, not used.
-/

namespace BihLaw.Findings.Bih0620

open BihLaw
open BihLaw.Findings.Bih0619 (uredbaSrc rulebookSrc uredbaValidity rulebookValidity endsBefore)

/-- One payment of the charge for the generally beneficial functions of forests. -/
structure Payment where
  /-- A legal person "registrovana za obavljanje djelatnosti na teritoriji Federacije" (čl. 48 st. 1). -/
  registeredInFederation : Bool
  /-- A part of a legal person "čije je sjedište van Federacije, a obavljaju djelatnost na teritoriji Federacije"
  (čl. 48 st. 1). -/
  partOfForeignPerson : Bool
  /-- Exempt under čl. 48 st. 3: a user of state forests, a public institution, a humanitarian organisation, or an
  association or foundation not carrying on an activity for profit. -/
  exempt : Bool
  /-- The payment is of the charge of čl. 48 st. 1 (0,07% of total revenue). -/
  usefulFunctionsCharge : Bool
  /-- It is paid as arrears of kind 722451 (tač. 5.8.2 rbr. 1): a reprogrammed obligation, one in enforced collection
  or one established in inspection, assessed under the Zakon o šumama or the Uredba (tač. 5.8.1). -/
  arrears722451 : Bool
  /-- The canton "na čijem području je prihod ostvaren" (čl. 48 st. 2). -/
  revenueCanton : Nat
  /-- The canton of the payer's seat ("prema sjedištu obveznika", tač. 5.8.3). -/
  seatCanton : Nat
  /-- The day of the payment. -/
  paidOn : Date

/-- The canton whose budget receives the 80%. -/
abbrev Canton := Nat

/-- Uredba čl. 48 st. 2 with st. 1: "Naknada iz stava 1. ovog člana uplaćuje se … prema mjestu ostvarenog prihoda u
omjeru od 20 % na posebni račun Budžeta Federacije BiH i 80 % u korist posebnog računa kantona na čijem području je
prihod ostvaren."

Conditions encoded: a legal person registered for an activity in the Federation, or a part of a foreign legal person
carrying on an activity there, pays the charge of st. 1; the exemptions of st. 3 are an exception. Compliant: the 80% to
the canton where the revenue was earned. -/
def uredba : Norm Payment Canton :=
  { source := uredbaSrc "čl. 48 st. 2",
    enacted := 20091231,
    scope := fun s =>
      (s.registeredInFederation = true ∨ s.partOfForeignPerson = true) ∧ s.usefulFunctionsCharge = true,
    exceptions := [{ source := uredbaSrc "čl. 48 st. 3", holds := fun s => s.exempt = true }],
    deontic := .duty fun s c => c = s.revenueCanton }

/-- Rulebook tač. 5.8.3 with tač. 5.8.1 and 5.8.2 rbr. 1: "Prihod iz tačke 5.8.2. rbr. 1. ovog pravilnika uplaćuje se:
20% iznosa na račun budžeta Federacije i 80% iznosa na račun budžeta kantona prema sjedištu obveznika."

Conditions encoded: a payment of the arrears of kind 722451. Compliant: the 80% to the canton of the payer's seat. -/
def rulebook : Norm Payment Canton :=
  { source := rulebookSrc "čl. 5.8 st. 3",
    enacted := 20200808,
    scope := fun s => s.arrears722451 = true,
    deontic := .duty fun s c => c = s.seatCanton }

/-- The witness: a company seated in Kanton Sarajevo (9) that earned its 2010 revenue through works in Tuzlanski
kanton (3) pays today (1. 12. 2026), as kind 722451, the arrears of the charge established in inspection. -/
def witness : Payment :=
  { registeredInFederation := true, partOfForeignPerson := false, exempt := false, usefulFunctionsCharge := true,
    arrears722451 := true, revenueCanton := 3, seatCanton := 9, paidOn := ⟨2026, 12, 1⟩ }

/-- **Read without dates, the two collide**: one payment's 80% cannot go to Tuzlanski kanton and to Kanton Sarajevo.
This is the collision MH-699 recorded; `not_genuine` shows the dates remove it. -/
theorem collide : Collide uredba rulebook witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp only [uredba, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion
  · intro c ⟨h1, h2⟩
    have h : (3 : Nat) = 9 := h1.symm.trans h2
    exact absurd h (by decide)

/-- The Uredba, dated by the day of the payment; no clause keeps it after its end. -/
def uredbaTime : Temporal Payment :=
  { validity := uredbaValidity Payment, source := uredbaSrc "čl. 62", time := fun s => s.paidOn, carryover := [] }

/-- The rulebook, dated by the day of the payment. -/
def rulebookTime : Temporal Payment :=
  { validity := rulebookValidity Payment, source := rulebookSrc "čl. 13 st. 3", time := fun s => s.paidOn }

/-- **Rejected on temporal scope.** The Uredba's čl. 48 st. 2, which applied until 6. 12. 2011 and is kept for no
later payment, and the rulebook's tač. 5.8.3, which applies from 8. 8. 2020, read on the day of the payment, are in no
genuine conflict, in either order, whatever they say. -/
theorem not_genuine :
    ¬ GenuineConflict (uredba.dated uredbaTime) (rulebook.dated rulebookTime) ∧
      ¬ GenuineConflict (rulebook.dated rulebookTime) (uredba.dated uredbaTime) :=
  not_genuine_of_endsBefore endsBefore (fun _ => rfl) rfl

/-- In the witness (a payment made in 2026) the rulebook governs and the Uredba does not. -/
theorem witness_governed_by_rulebook_only :
    (rulebook.dated rulebookTime).applies witness ∧ ¬ (uredba.dated uredbaTime).applies witness := by
  refine ⟨Norm.dated_applies.2 ⟨collide.2.1, ?_⟩, fun h => ?_⟩
  · show (⟨2020, 8, 8⟩ : Date) ≤ witness.paidOn ∧ (True ∨ _)
    exact ⟨by decide, Or.inl trivial⟩
  · obtain ⟨_, _, hu | ⟨_, he, _⟩⟩ := Norm.dated_applies.1 h
    · have : witness.paidOn < (⟨2011, 12, 7⟩ : Date) := hu
      exact absurd this (by decide)
    · cases he

/-- Control: a payer that earned its revenue in the canton of its seat pays the 80% to the same canton under both: no
collision even without dates. -/
theorem no_collision_same_canton (s : Payment) (h : s.revenueCanton = s.seatCanton) : ¬ Collide uredba rulebook s := by
  intro ⟨_, _, hc⟩
  exact hc s.seatCanton ⟨h.symm, rfl⟩

end BihLaw.Findings.Bih0620
