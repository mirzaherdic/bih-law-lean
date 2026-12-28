import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3961 (rejected): a mortgage entered more than 30 years ago is not entered (Brčko Zakon o registru zemljišta čl. 237 st. 2) vs the other real rights are entered with their old priority (čl. 266 st. 4, 267 st. 3)

Decided in MH-2777. Act: Zakon o registru zemljišta i prava na zemljištu (11/01 …; no amendment touches these articles).

* čl. 237 st. 2: 'Smatra se da ne odgovara stvarnom stanju i neće se upisati u zemljišnu knjigu hipoteka čiji je upis stariji od 30 godina računajući unazad od dana izlaganja podataka.'
* čl. 266 st. 4: 'Ostala stvarna prava koja su postojala na nekretnini u društvenom vlasništvu kao i provedene zabilješke upisaće se s onim prvenstvenim redom kako su bila upisana u zemljišnoj knjizi koja se zatvara odnosno knjizi položenih ugovora.'
  Čl. 267 st. 3 says the same for land-register bodies that are merged.

**Čl. 266 and 267 carry over what the founding procedure has established.** Grounds:
* čl. 243: 'Registar se izrađuje na osnovu novog premjera i utvrđenih prava na zemljištu upisanih u zemljišnu knjigu u skladu sa ovim zakonom.' A right not established has no place in it;
* čl. 227 st. 1 item 3 makes establishing the rights (čl. 228 to 242) a step of the founding of every Register, st. 2 defines it as 'određivanje upisa nespornih prava na nekretninama u Registar', and čl. 239 st. 2 has the council's ruling name the rights and
  order the entry. No article takes social property or merged bodies out of that procedure;
* čl. 237 st. 1 takes an old entry only 'ako se ustanovi da taj upis odgovara stvarnom stanju'. If čl. 266 st. 4 ordered every old entry to be entered, this check would fall away for all social property, not only for old mortgages;
* čl. 266 st. 4 and 267 st. 3 say with what priority the rights are entered.

This is an inference: čl. 266 and 267 do not name čl. 237 or 243. It is written as an exception; `conflict_without_limit` is the reading without it.
-/

namespace BihLaw.Findings.Bih3961

open BihLaw

inductive Property where
  /-- entered as social property (čl. 266 st. 4) -/
  | social
  /-- several land-register bodies that are merged (čl. 267 st. 3) -/
  | merged
  | other
  deriving DecidableEq, Repr

/-- An encumbrance or other real right, not ownership or a right of use, found in the book being closed when the Register is founded. -/
structure OldEntry where
  property : Property
  mortgage : Bool
  /-- full years between the entry and the day of the public display -/
  years : Nat
  /-- some days more than those full years -/
  daysOver : Bool
  /-- the council found that the entry agrees with the real state (čl. 237 st. 1) -/
  agrees : Bool
  deriving DecidableEq, Repr

inductive Treatment where
  /-- entered in the Register with its old priority -/
  | entered
  | leftOut
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o registru zemljišta i prava na zemljištu",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08 (čl. 161–224 repealed by 2/12)", article }

/-- A mortgage whose entry is older than 30 years. -/
def OldMortgage (e : OldEntry) : Prop :=
  e.mortgage = true ∧ (30 < e.years ∨ (e.years = 30 ∧ e.daysOver = true))

/-- Čl. 237 st. 2 (quoted above). -/
def notEntered : Norm OldEntry Treatment :=
  { source := src "čl. 237 st. 2", scope := OldMortgage, deontic := .duty fun _ c => c = .leftOut }

/-- A right established in the procedure: the entry agrees with the real state, and čl. 237 st. 2 does not deem that it does not. -/
def Established (e : OldEntry) : Prop := e.agrees = true ∧ ¬ OldMortgage e

/-- Čl. 266 st. 4 and čl. 267 st. 3 as they stand alone. -/
def carriedOverAlone : Norm OldEntry Treatment :=
  { source := src "čl. 266 st. 4, čl. 267 st. 3"
    scope := fun e => e.property = .social ∨ e.property = .merged
    deontic := .duty fun _ c => c = .entered }

/-- The same with the limit of čl. 243: only established rights go into the Register. -/
def carriedOver : Norm OldEntry Treatment :=
  { carriedOverAlone with exceptions := [{ source := src "čl. 243", holds := fun e => ¬ Established e }] }

/-- Wherever čl. 237 st. 2 applies, čl. 243 takes the mortgage out of čl. 266 and 267. -/
theorem no_collision (e : OldEntry) : ¬ Collide notEntered carriedOver e :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) (fun he => he.2 h.1.1)

theorem not_genuine : ¬ GenuineConflict notEntered carriedOver :=
  fun ⟨e, hg⟩ => no_collision e hg.1

/-- Čl. 266 st. 4 keeps its field: a younger mortgage that agrees with the real state is carried over. -/
theorem still_carries_over : carriedOver.applies ⟨.social, true, 10, false, true⟩ := by
  refine ⟨Or.inl rfl, ?_⟩
  intro x hx
  simp only [carriedOver, List.mem_singleton] at hx
  subst hx
  exact fun h => h ⟨rfl, fun ho => by rcases ho.2 with h | h <;> simp at h⟩

/-- A mortgage 31 years old on social property, for a loan still being repaid. -/
def witness : OldEntry := ⟨.social, true, 31, false, true⟩

/-- Control, the reading not taken: without the limit of čl. 243 the witness must be both left out and entered. The conditions cross and both stand in one act, so nothing decides. -/
theorem conflict_without_limit : GenuineConflict notEntered carriedOverAlone :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide)⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ h => Treatment.noConfusion (Eq.trans (Eq.symm h.1) h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with property := .other }) ⟨rfl, Or.inl (by decide)⟩
        (fun h => by rcases h with h | h <;> exact Property.noConfusion h))
      (not_moreSpecific_of (t := { witness with mortgage := false }) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3961
