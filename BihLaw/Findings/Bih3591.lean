import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3591 (rejected): contribution base of a textile worker of a resident employer: 25% of the average gross wage (RS Zakon o doprinosima čl. 16 st. 1) vs not below the lowest gross wage (čl. 10a st. 1)

Decided in MH-2441. The first part (source, the worker) is shared with BIH-3592 and BIH-3593.

Zakon o doprinosima ("ZD"):
* čl. 10 st. 1: 'Osnovica doprinosa je ukupan prihod obveznika doprinosa na koji se plaća porez na dohodak …'; st. 2: 'Izuzetno od stava 1. ovog člana osnovicom
  doprinosa smatraju se i posebno određene osnovice za pojedine kategorije obveznika utvrđene ovim zakonom.'
* čl. 10a st. 1: 'Osnovica doprinosa za lica koja su obveznici doprinosa iz člana 3. stav 1. tačka 1) ovog zakona ne može biti niža od najniže bruto plate u Republici …'
* čl. 16 st. 1: 'Osnovica doprinosa za obveznike doprinosa iz člana 3. stav 1. tačka 12) ovog zakona iznosi 25% prosječne bruto plate u Republici za prethodnu godinu …'

**What čl. 10a limits.** It fixes no base; it is a floor under one that another article gives. Three things say that this is the general base of čl. 10 st. 1, the wage:
1. čl. 24 says for each base when the duty to pay arises: 'na osnovicu iz člana 10. stav 1. i člana 16. stav 1, čl. 16a. i 16b' (st. 1), 'iz čl. 11, 12, 13, 14. i 15. i člana 16.
   stav 2' (st. 4). Čl. 10a is in neither list, though 132/22 čl. 3 amended the first after čl. 10a was in force (49/21).
2. čl. 10a st. 2 measures the floor against 'zbir ličnih primanja', which is the base of čl. 10 st. 1 and not a share of the average wage.
3. čl. 16 st. 1 is a base 'posebno određena' for a category, and čl. 10 st. 2 puts such a base in the place of the general one.
So the floor goes where the base it limits goes: čl. 10 st. 2 is an exception of čl. 10a too. An inference from the act's structure, no clause: `conflict_if_floor_is_general` is
the reading not taken. The question whether tač. 12 takes a person out of tač. 1 need not be answered here: both points may name the worker.
-/

namespace BihLaw.Findings.Bih3591

open BihLaw BihLaw.Patterns

/-! ## Shared by BIH-3591, 3592, 3593 -/

/-- A provision of the RS law on contributions. -/
def zd (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o doprinosima",
    gazette := "Službeni glasnik Republike Srpske 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25",
    article := article }

/-- Who employs the worker. -/
inductive Employer where
  /-- čl. 3 st. 1 tač. 1: 'zaposleno kod pravnog ili fizičkog lica – rezidenta Republike' -/
  | resident
  /-- čl. 3 st. 1 tač. 4: 'na teritoriji Republike zaposleno kod pravnog ili fizičkog lica – nerezidenta Republike' -/
  | nonResident
  deriving DecidableEq, Repr

/-- An employed person, insured and so a 'rezident' in the sense of čl. 9 st. 1, in one month. Amounts in fening. -/
structure Worker where
  employer : Employer
  /-- 'zaposleno u oblasti proizvodnje tekstila, odjeće, kože i proizvoda od kože, u skladu sa klasifikacijom djelatnosti Republike' -/
  textile : Bool
  /-- Gross wage. -/
  wage : Nat
  /-- 'prosječna bruto plata u Republici za prethodnu godinu' -/
  average : Nat
  /-- 'najniža (bruto) plata u Republici' for the month. -/
  lowest : Nat
  /-- čl. 3 st. 1 tač. 13: employed by an employer with its seat in RS, registered in the single system, sent by it to work abroad, 'dok traje upućivanje' -/
  posted : Bool
  /-- 'međunarodnim ugovorom … drugačije određeno' (tač. 4) -/
  treatyOtherwise : Bool
  deriving Repr

/-- The base on which the contributions are calculated, in fening. -/
abbrev Base := Nat

/-- Čl. 3 st. 1 tač. 12: textile, clothing or leather work, 'a koje ostvaruje platu manju od prosječne bruto plate u Republici za prethodnu godinu'. -/
def item12 (w : Worker) : Prop := w.textile = true ∧ w.wage < w.average

/-- Čl. 16 st. 1 (quoted above). Conditions: the person of čl. 3 st. 1 tač. 12. The base is exactly a quarter of the average gross wage. -/
def cl16 : Norm Worker Base :=
  { source := zd "čl. 16 st. 1", scope := item12, deontic := .duty fun w b => 4 * b = w.average }

/-! ## BIH-3591 -/

/-- Čl. 10a st. 1 (quoted above). Conditions: the person of čl. 3 st. 1 tač. 1, here an employee of a resident. The base is not below the lowest gross wage. -/
def floorLiteral : Norm Worker Base :=
  { source := zd "čl. 10a st. 1", scope := fun w => w.employer = .resident, deontic := .duty fun w b => w.lowest ≤ b }

/-- Čl. 10 st. 2 with čl. 16 st. 1: a category with a base of its own does not have the general base, nor its floor. -/
def ownBase : Exception Worker := { source := zd "čl. 10 st. 2", holds := item12 }

/-- Čl. 10a st. 1 as the floor of the general base. -/
def floor10a : Norm Worker Base := { floorLiteral with exceptions := [ownBase] }

/-- The floor never meets the 25% base: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict cl16 floor10a :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 ownBase (List.mem_cons_self ..) hc.1.1

/-- The floor keeps its use: it governs every other employee of a resident. -/
theorem floor_applies_to_others (w : Worker) (h : w.employer = .resident) (ht : w.textile = false) : floor10a.applies w := by
  refine ⟨h, ?_⟩
  intro e he
  rcases List.mem_singleton.1 he with rfl
  intro hi
  exact Bool.noConfusion (ht.symm.trans hi.1)

/-- A seamstress of a resident company in a month in which the lowest wage is more than a quarter of the average (example amounts: 1.000 of 2.000 KM). -/
def seamstress : Worker :=
  { employer := .resident, textile := true, wage := 120000, average := 200000, lowest := 100000, posted := false, treatyOtherwise := false }

/-- Control, the reading not taken: were čl. 10a a floor for every base of a person of tač. 1, the two would collide and nothing would order them. -/
theorem conflict_if_floor_is_general : GenuineConflict cl16 floorLiteral := by
  refine genuine_of_one_act (s := seamstress) (t₁ := { seamstress with employer := .nonResident }) (t₂ := { seamstress with textile := false })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩ rfl
    ⟨rfl, by decide⟩ (fun h => Employer.noConfusion h) rfl (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro (b : Nat) ⟨h, h'⟩
  have h1 : 4 * b = 200000 := h
  have h2 : 100000 ≤ b := h'
  omega

end BihLaw.Findings.Bih3591
