import BihLaw.Defeasible

/-!
# BIH-1907 (rejected): lost official passport: declared invalid by a decision of the authority (state travel documents law čl. 19a st. 2) vs advertised as invalid by its holder (rulebook 79/21 čl. 11 st. 3)

Formalized in MH-1393. State Zakon o putnim ispravama BiH (Službeni glasnik BiH 4/97 to 60/13), Pravilnik o izdavanju službenih pasoša i viza (79/21, in force
5. 1. 2022), Uputstvo o načinu dostavljanja podataka u centralnu evidenciju o oduzetim, izgubljenim … putnim ispravama (45/09, in force 17. 6. 2009).

* Law čl. 19a st. 2: 'Nadležni organ će rješenjem proglasiti putnu ispravu nevažećom.' St. 4: 'Putna isprava proglašava se nevažećom u "Službenom glasniku BiH",
  službenim glasilima entiteta ili Brčko Distrikta Bosne i Hercegovine.'
* Rulebook čl. 11 st. 3: a new passport may be issued 'nakon što se utvrde okolnosti njegova nestanka i nestali pasoš oglasi nevažećim u "Službenom glasniku BiH".
  Oglašavanje nevažećim vrši osoba na koju je pasoš izdat.'

**Why it is rejected: both can be followed.** The law's st. 2 is about the decision, the rulebook's sentence about the notice in the gazette: 'oglasi … u "Službenom
glasniku BiH"' is what 'oglašavanje' takes up. The law does not say who places the notice. The rules on lost documents keep the two steps apart: 45/09 čl. 4 st. 1 has the
authority adopt 'rješenje o proglašavanju nevažećom', st. 3 then speaks of 'objavljivanje'. The Ministry decides, the holder advertises, and every duty is met (`both_honoured`).
Čl. 13 of the rulebook, titled 'Oglašavanje pasoša nevažećim', has the Ministry 'proglasiti nevažećim' a passport not returned: another case, and its text has
the authority declare, as the law does.

**Who places the notice.** 45/09 čl. 4 st. 3 gives it to the authority ('nadležni organ će izvršiti objavljivanje'), for every travel document. That rule and the
rulebook's do collide, but both are bylaws of the state and neither was issued under the other: the rulebook is later and only for official passports, and it prevails
(`publication_settled`).

**The reading not taken.** If the holder's notice stood in place of the decision, the rulebook would break the law (`conflict_if_holder_declares`). It does not say so.
-/

namespace BihLaw.Findings.Bih1907

open BihLaw

/-- A travel document reported lost. -/
structure Loss where
  /-- an official passport -/
  official : Bool
  deriving DecidableEq, Repr

inductive Actor where
  | authority
  | holder
  deriving DecidableEq, Repr

structure Steps where
  /-- who declares the document invalid by a decision or in its place -/
  declaredBy : Actor
  /-- who places the notice in the gazette -/
  noticeBy : Option Actor
  deriving Repr

def travelLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 19a st. 2" }

def officialRulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju službenih pasoša i viza",
    gazette := "Službeni glasnik BiH 79/21", article := "čl. 11 st. 3" }

def lossInstruction : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o načinu dostavljanja podataka u centralnu evidenciju o oduzetim, izgubljenim, uništenim ili ukradenim putnim ispravama BiH",
    gazette := "Službeni glasnik BiH 45/09", article := "čl. 4 st. 3" }

/-- Law čl. 19a st. 2 and 4 (quoted above): every lost travel document. Compliant: the authority declares it invalid and a notice appears. -/
def authorityDecides : Norm Loss Steps :=
  { source := travelLaw
    enacted := 19971231
    scope := fun _ => True
    deontic := .duty fun _ c => c.declaredBy = .authority ∧ c.noticeBy.isSome = true }

/-- Rulebook čl. 11 st. 3 (quoted above): a lost official passport. Compliant: the holder places the notice. -/
def holderAdvertises : Norm Loss Steps :=
  { source := officialRulebook
    enacted := 20220105
    scope := fun l => l.official = true
    deontic := .duty fun _ c => c.noticeBy = some .holder }

/-- The authority decides, the holder advertises. -/
theorem both_honoured (l : Loss) : ¬ Collide authorityDecides holderAdvertises l :=
  fun hc => hc.2.2 ⟨.authority, some .holder⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict authorityDecides holderAdvertises :=
  fun ⟨l, hc, _⟩ => both_honoured l hc

/-! ## Who places the notice -/

/-- 45/09 čl. 4 st. 3: for every travel document the authority publishes. -/
def authorityPublishes : Norm Loss Steps :=
  { source := lossInstruction
    enacted := 20090617
    scope := fun _ => True
    deontic := .duty fun _ c => c.noticeBy = some .authority }

/-- The rulebook is later and narrower, and no rule points to the instruction. -/
theorem publication_settled : Settled holderAdvertises authorityPublishes := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨false⟩ trivial) (fun h => Bool.noConfusion h)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h

/-! ## The reading not taken -/

/-- The holder's act in place of the decision. -/
def holderDeclares : Norm Loss Steps :=
  { holderAdvertises with deontic := .duty fun _ c => c.declaredBy = .holder }

theorem conflict_if_holder_declares : GenuineConflict authorityDecides holderDeclares :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => Actor.noConfusion (h1.1.symm.trans h2)⟩,
    unsettled_of_rank_ne (by simp [authorityDecides, holderDeclares, holderAdvertises, travelLaw, officialRulebook]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1907
