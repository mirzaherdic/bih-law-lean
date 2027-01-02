import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2637: night, Sunday and holiday work of a police officer of the institutions of BiH: money or free hours as the minister sets (PS čl. 97 st. 5) vs fixed percentages (PL čl. 36 st. 1). Rejected

Formalized in MH-1922.

Zakon o policijskim službenicima Bosne i Hercegovine (Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12; the Parliamentary Assembly's unofficial consolidated text; "PS"):
* čl. 97 st. 2: 'Posebnim uslovima smatraju se: rad po vanrednom rasporedu, rad u dvokratnoj smjeni, rad u smjenama, rad subotom, nedjeljom, praznicima i ostalim slobodnim danima, rad noću i rad na pojedinim lokacijama.'
* čl. 97 st. 5 (as in 27/04): 'Za poslove iz stava 2. ovog člana policijski službenici imaju pravo na naknadu u novcu ili slobodnim satima. Na prijedlog rukovodioca, ministar će podzakonskim aktom utvrditi način isplate i
  iznos ovih naknada.'
* čl. 84 st. 2 (added by 35/09 čl. 15): 'Naknade policijskom službeniku su plaća, dodaci i ostale naknade propisane Zakonom o plaćama i naknadama u institucijama Bosne i Hercegovine.' The old st. 1, which PL čl. 60 ended,
  had 'propisane ovim zakonom'.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), in force from 1. 7. 2008:
* čl. 36 st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog ili rada u dane državnih praznika zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne plaće, srazmjerno vremenu trajanja tog
  rada, uvećanom za procenat kako slijedi': overtime 25%, non-working days 25%, night 30%, Sunday and state holidays 35%.
* čl. 36 st. 2: item a (overtime) is applied in accordance with the labour law and PS. St. 4: professional soldiers have a rule of their own. Nothing takes police officers out of items b to d.

Reading taken: PS čl. 84 st. 2 sends the allowances of officers to PL, so čl. 97 st. 5 keeps only the work PL has no allowance for (shifts, split shifts, an extraordinary roster, Saturdays, certain places). It is no clause
'osim ako', so an inference (`docs/method/conflicts.md`, "A law that refers a matter to another law"): written as an `Exception`. It does not empty čl. 97 st. 5 (`keeps_own_field`).
The Council of Ministers' decision 4/09 čl. 1, 4 and 5 applies the percentages to officers and names PS čl. 96 to 98.
Without that reading: compared whole, the two rules cross and the later PL prevails (`settled_without_reference`); only night, Sunday or holiday work of officers taken alone is a narrower, earlier rule (`conflict_if_items_alone`).
PL čl. 58 points the same way: until its bylaws, 'postojeći zakoni' on pay apply 'ako nisu u suprotnosti s ovim zakonom' (MH-1878: an earlier special pay law gives way where it is contrary), so also in that reading
čl. 97 st. 5 would give way.
-/

namespace BihLaw.Findings.Bih2637

open BihLaw

inductive Person where
  | police
  | soldier
  | otherEmployee
  deriving DecidableEq, Repr

inductive Kind where
  | overtime
  | nonWorkingDay
  | night
  | sunday
  | stateHoliday
  /-- the other special conditions of PS čl. 97 st. 2: shifts, split shift, extraordinary roster, Saturday, certain places -/
  | otherSpecial
  deriving DecidableEq, Repr

/-- Work done by an employee of an institution of BiH. -/
structure Work where
  person : Person
  kind : Kind
  deriving DecidableEq, Repr

inductive Compensation where
  /-- the basic salary for the time, increased by so many percent -/
  | money (percent : Nat)
  | freeHours
  deriving DecidableEq, Repr

/-- The percentages of PL čl. 36 st. 1. -/
def rate : Kind → Nat
  | .overtime => 25
  | .nonWorkingDay => 25
  | .night => 30
  | .sunday => 35
  | .stateHoliday => 35
  | .otherSpecial => 0

def lawAct : String := "Zakon o policijskim službenicima Bosne i Hercegovine"

def psSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

def plSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- PS čl. 97 st. 5 without čl. 84 st. 2.

Conditions: a police officer; work in the special conditions of st. 2, which do not name overtime. Allowed: free hours, or money in the amount the minister sets. -/
def ministerAlone : Norm Work Compensation :=
  { source := psSource "čl. 97 st. 5"
    enacted := 20040623
    scope := fun w => w.person = .police ∧ w.kind ≠ .overtime
    deontic := .permission fun _ _ => True }

/-- PS čl. 97 st. 5 with čl. 84 st. 2 as an exception: for work that PL has an allowance for, the allowance is that of PL. -/
def minister : Norm Work Compensation :=
  { ministerAlone with exceptions := [{ source := psSource "čl. 84 st. 2", holds := fun w => w.kind ≠ .otherSpecial }] }

/-- PL čl. 36 st. 1 (quoted above).

Conditions: an employee; one of the kinds of work it lists. Exception: st. 4, professional soldiers. Compliant: money at the fixed percentage. -/
def payLaw : Norm Work Compensation :=
  { source := plSource "čl. 36 st. 1"
    enacted := 20080701
    scope := fun w => w.kind ≠ .otherSpecial
    exceptions := [{ source := plSource "čl. 36 st. 4", holds := fun w => w.person = .soldier }]
    deontic := .duty fun w c => c = .money (rate w.kind) }

/-- In every case of the pay law's rule the special rule on officers has sent the allowance to that law: no situation falls under both. -/
theorem not_genuine : ¬ GenuineConflict minister payLaw :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

/-- The reference leaves čl. 97 st. 5 its own field. -/
theorem keeps_own_field : minister.applies { person := .police, kind := .otherSpecial } :=
  ⟨⟨rfl, by decide⟩, fun _ he hh => by cases List.mem_singleton.1 he; exact hh rfl⟩

def nightShift : Work := { person := .police, kind := .night }

theorem payLaw_applies_nightShift : payLaw.applies nightShift :=
  ⟨by show Kind.night ≠ Kind.otherSpecial; decide, fun _ he hh => by cases List.mem_singleton.1 he; exact Person.noConfusion hh⟩

/-- Control: without čl. 84 st. 2 the texts collide for a night shift of an officer (free hours allowed, money ordered). -/
theorem collide_without_reference : Collide ministerAlone payLaw nightShift :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, payLaw_applies_nightShift, .freeHours, trivial, fun h => Compensation.noConfusion h⟩

/-- Control: also without čl. 84 st. 2 the later pay law prevails when the two rules are compared whole, for neither is strictly narrower. -/
theorem settled_without_reference : Settled payLaw ministerAlone := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : Kind.otherSpecial ≠ Kind.otherSpecial := hp.2.2.1 { person := .police, kind := .otherSpecial } ⟨rfl, by decide⟩
    exact h rfl
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control, the reading not taken: no reference, and of čl. 97 st. 5 only the kinds of work the pay law lists too. -/
def ministerItems : Norm Work Compensation :=
  { ministerAlone with scope := fun w => w.person = .police ∧ w.kind ≠ .overtime ∧ w.kind ≠ .otherSpecial }

/-- Then the earlier rule is the narrower one, *specialis* and *posterior* point opposite ways and the conflict would be genuine. -/
theorem conflict_if_items_alone : GenuineConflict ministerItems payLaw := by
  refine ⟨nightShift, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, payLaw_applies_nightShift, .freeHours, trivial, fun h => Compensation.noConfusion h⟩, ?_⟩
  apply unsettled_specialis_posterior
  · exact ⟨rfl, rfl, fun _ h => h.2.2, { person := .otherEmployee, kind := .night }, by show Kind.night ≠ Kind.otherSpecial; decide, fun h => Person.noConfusion h.1⟩
  · exact ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2637
