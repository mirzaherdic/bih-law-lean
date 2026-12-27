import BihLaw.Definitions

/-!
# BIH-3839, cross-check (MH-2582)

Second formalization, written without reading `BihLaw.Findings.Bih3839` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2582 and the text in `corpus/rs/zakon-o-porezu-na-dobit/`
(94/15 with 1/17, 58/19, 48/24 and 114/25 applied by the project).

**The set.** The act says twice what a 'nerezident' is, each time for the whole act: čl. 2 tač. 2 ("Pojmovi u smislu ovog
zakona imaju sljedeće značenje") and čl. 3a st. 2. No other article defines it. Čl. 2 tač. 2 uses 'pravno lice', which
čl. 2 tač. 1 defines, so that definition is in the set too. Čl. 3a st. 1 defines 'rezident', which neither definition of
'nerezident' uses; it is stated beside the set (`Resident`).

**Both are in force and of equal rank.** 1/17 inserted čl. 3a (its čl. 2) and in the same law put the word 'nerezident'
into čl. 2 tač. 2 (its čl. 12, 'strano pravno lice' → 'nerezident' in the whole text). It kept both, so čl. 3a st. 2
does not silently replace čl. 2 tač. 2, and neither says it gives way.

**The readings.** Čl. 3a st. 2: "čije se sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja nalazi izvan
teritorije Bosne i Hercegovine".

* `Odnosno.either` ('or'; the claim's reading, on which `defect` rests): a seat in the RS and management abroad.
* `Odnosno.both` ('and'): the definitions fail too, on another company, with its seat abroad and managed from the RS
  (`both_unsatisfiable`).
* `Odnosno.seatFirst` (the place of management counts only for a person without a seat): the two agree on every person
  with a seat, so the finding would fall for companies (`seatFirst_agree`). This reading leaves the place
  of management no work for a company, though čl. 3a st. 1 makes it a ground of residence of its own ('ili').

'Pravno lice' in čl. 2 tač. 2: tač. 1 taken literally covers only persons registered under RS law, so a foreign company
would be none. The result does not depend on it: the witness is registered in the RS, and `defect` holds with the meaning
of tač. 1 (`literal`) and with the ordinary one (`ordinary_defect`).
-/

namespace BihLaw.Findings.Bih3839CrossCheck

open BihLaw.Definitions

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

inductive Term where
  | pravnoLice
  | nerezident
  deriving DecidableEq

inductive Place where
  | rs
  | fbih
  | brcko
  | abroad
  deriving DecidableEq

/-- "u inostranstvu", "izvan teritorije Bosne i Hercegovine": the same places. -/
def Place.outsideBiH : Place → Bool
  | .abroad => true
  | _ => false

/-- A person the act may tax. -/
structure Person where
  /-- a legal person in the ordinary sense, under whatever law -/
  legalPerson : Bool
  /-- "registrovano za samostalno obavljanje djelatnosti radi sticanja dobiti u skladu sa zakonima Republike Srpske" -/
  registeredForProfitInRS : Bool
  /-- "sjedište", if it has one -/
  seat : Option Place
  /-- "mjesto stvarne uprave i nadzora poslovanja" -/
  management : Place

def seatOutside (p : Person) : Bool :=
  match p.seat with
  | some q => q.outsideBiH
  | none => false

/-- How "odnosno" joins the seat and the place of management. -/
inductive Odnosno where
  | either
  | both
  | seatFirst

/-- How "pravno lice" in čl. 2 tač. 2 is read. -/
inductive LegalPerson where
  /-- as čl. 2 tač. 1 defines it -/
  | literal
  /-- in the ordinary sense, a legal person of any state -/
  | ordinary

/-- čl. 2 tač. 1. -/
def pravnoLice : LegalPerson → Definition Term Person
  | l =>
    { term := .pravnoLice, source := source "čl. 2 tač. 1", scope := "Pojmovi u smislu ovog zakona"
      quote := "pravno lice je lice koje je registrovano za samostalno obavljanje djelatnosti radi sticanja dobiti u skladu sa zakonima Republike Srpske"
      meaning := fun _ p => match l with
        | .literal => p.registeredForProfitInRS
        | .ordinary => p.legalPerson }

/-- čl. 2 tač. 2. -/
def point2 : Definition Term Person :=
  { term := .nerezident, source := source "čl. 2 tač. 2", scope := "Pojmovi u smislu ovog zakona"
    quote := "nerezident je pravno lice koje ima sjedište u inostranstvu"
    meaning := fun m p => m .pravnoLice p && seatOutside p }

/-- čl. 3a st. 2. Its paragraph gives no narrower scope. -/
def art3a : Odnosno → Definition Term Person
  | o =>
    { term := .nerezident, source := source "čl. 3a st. 2", scope := ""
      quote := "Nerezident je lice čije se sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja nalazi izvan teritorije Bosne i Hercegovine."
      meaning := fun _ p => match o with
        | .either => seatOutside p || p.management.outsideBiH
        | .both => seatOutside p && p.management.outsideBiH
        | .seatFirst => match p.seat with
          | some q => q.outsideBiH
          | none => p.management.outsideBiH }

def readingsTaken : List Reading :=
  [{ words := "čije se sjedište, odnosno mjesto stvarne uprave i nadzora poslovanja nalazi izvan teritorije Bosne i Hercegovine"
     source := source "čl. 3a st. 2"
     taken := "'odnosno' as 'or': either place outside BiH makes a non-resident"
     why := "čl. 3a st. 1 makes each of the two places a ground of its own ('ili'). Read as 'and' the definitions fail on another company; read as 'the management if there is no seat' they agree on every person with a seat." },
   { words := "Nerezident je"
     source := source "čl. 3a st. 2"
     taken := "a complete definition for the whole act, beside čl. 2 tač. 2"
     why := "1/17 inserted it and reworded čl. 2 tač. 2 in the same law, keeping both; neither gives way to the other." }]

def definitions (o : Odnosno) (l : LegalPerson) : DefinitionSet Term Person :=
  { defs := [pravnoLice l, point2, art3a o]
    defined := fun t => by
      cases t
      · exact ⟨pravnoLice l, by simp, rfl⟩
      · exact ⟨point2, by simp, rfl⟩
    readings := readingsTaken }

/-- What a satisfying meaning must do on one person. -/
theorem forced {o : Odnosno} {l : LegalPerson} {m : Term → Person → Bool} (h : (definitions o l).Satisfied m)
    (p : Person) :
    ((pravnoLice l).meaning m p && seatOutside p) = (art3a o).meaning m p := by
  have h1 := congrFun (h (pravnoLice l) (by simp [definitions])) p
  have h2 := congrFun (h point2 (by simp [definitions])) p
  have h3 := congrFun (h (art3a o) (by simp [definitions])) p
  change m .pravnoLice p = _ at h1
  change m .nerezident p = (m .pravnoLice p && seatOutside p) at h2
  change m .nerezident p = _ at h3
  rw [← h1, ← h2, h3]

/-- A company registered with its seat in the RS and managed from abroad. -/
def witness : Person :=
  { legalPerson := true, registeredForProfitInRS := true, seat := some .rs, management := .abroad }

theorem either_unsatisfiable (l : LegalPerson) : DefinitionUnsatisfiable (definitions .either l) :=
  unsatisfiable_of fun _ h => by
    have := forced h witness
    cases l <;> exact Bool.noConfusion (show false = true from this)

/-- Čl. 2 tač. 2 says the company is no non-resident (its seat is in the RS), čl. 3a st. 2 says it is one (it is managed
from outside BiH): no meaning of 'nerezident' satisfies both. -/
theorem defect : DefinitionUnsatisfiable (definitions .either .literal) := either_unsatisfiable .literal

/-- The same with 'pravno lice' in the ordinary sense. -/
theorem ordinary_defect : DefinitionUnsatisfiable (definitions .either .ordinary) := either_unsatisfiable .ordinary

/-- čl. 3a st. 1: "pravno lice koje ispunjava jedan od sljedećih uslova: 1) sjedište … je upisano u registar poslovnih
subjekata u Republici Srpskoj ili 2) mjesto stvarne uprave i nadzor poslovanja … nalazi se na teritoriji Republike
Srpske". The registered seat is read as a seat in the RS of a person registered there. -/
def Resident (p : Person) : Prop :=
  p.registeredForProfitInRS = true ∧ (p.seat = some .rs ∨ p.management = .rs)

/-- The witness is a resident under čl. 3a st. 1 and a non-resident under st. 2. -/
theorem witness_both : Resident witness ∧ (art3a .either).meaning (fun _ _ => false) witness = true :=
  ⟨⟨rfl, Or.inl rfl⟩, rfl⟩

/-! ## The other readings of 'odnosno' -/

/-- A company with its seat abroad, managed from the RS. -/
def managedFromRS : Person :=
  { legalPerson := true, registeredForProfitInRS := false, seat := some .abroad, management := .rs }

/-- With 'odnosno' as 'and' the definitions fail on that company: čl. 2 tač. 2 says yes, čl. 3a st. 2 no. -/
theorem both_unsatisfiable : DefinitionUnsatisfiable (definitions .both .ordinary) :=
  unsatisfiable_of fun _ h => Bool.noConfusion (show true = false from forced h managedFromRS)

/-- With the seat first the two definitions agree on every legal person that has a seat. -/
theorem seatFirst_agree (p : Person) (hl : p.legalPerson = true) (hs : p.seat.isSome = true)
    (m : Term → Person → Bool) (hm : m .pravnoLice p = p.legalPerson) :
    point2.meaning m p = (art3a .seatFirst).meaning m p := by
  obtain ⟨q, hq⟩ := Option.isSome_iff_exists.1 hs
  simp [point2, art3a, seatOutside, hm, hl, hq]

end BihLaw.Findings.Bih3839CrossCheck
