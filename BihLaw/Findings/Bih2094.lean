import BihLaw.Defeasible

/-!
# BIH-2094 (rejected): the woman whose recognition of maternity got no consent: the time limit of čl. 74 (FBiH Porodični zakon čl. 65 st. 2) vs one year from the notice (čl. 73)

Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda
FBiH)); the correction 41/05 was not read. Formalized in MH-1518.

* Čl. 65 st. 1: the registrar tells the person who recognised maternity or paternity whether the consent was obtained. St. 2: 'Ako pristanak, odnosno
  saglasnost iz stava 1. ovog člana nisu dati u predviđenom roku, osoba koja je priznala materinstvo ili očinstvo može pokrenuti sudski postupak za
  utvrđivanje materinstva ili očinstva u roku određenom u članu 74., odnosno u stavu 2. člana 76. ovog Zakona.'
* Čl. 73: 'Žena koja sebe smatra majkom djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od jedne godine od prijema obavijesti o tome da nije
  pribavljena saglasnost organa starateljstva, odnosno pristanak djeteta iz člana 60. ovog Zakona, a najkasnije do navršene 18. godine života djeteta.'
* Čl. 74: 'Muškarac koji sebe smatra ocem djeteta može podnijeti tužbu radi utvrđivanja materinstva u roku od šest mjeseci od dana saznanja za rođenje
  djeteta, a najkasnije do navršene 18. godine života djeteta.'
* Čl. 76 st. 2: the man who considers himself the father sues for paternity within one year of the notice that the consent was not obtained.

**Why the act settles it.** Čl. 65 st. 2 has no time limit of its own; it points to another article. Taken as printed, it gives the woman the limit of čl. 74.
Čl. 73 is the narrower rule: it asks for everything čl. 65 st. 2 asks for on maternity (a recognition, no consent given) and for the notice of st. 1 besides, and
čl. 65 st. 2 also covers paternity and the time before the notice. *Lex specialis*: one year from the notice (`settled`), also when čl. 65 st. 2 is
taken for maternity alone (`settled_maternity_only`). The number 74 is in all likelihood a slip for 73: čl. 74 is on a man, čl. 73 on this woman, and
the paternity half of the sentence points to the exact counterpart of čl. 73 (one year from the same notice). Read so, the two are one rule
(`no_collision_intended`). On either way of reading she has the year of čl. 73.

**The reading not taken.** If the notice in čl. 73 only starts the time and is no condition, the two rules on maternity have the same conditions
and specialis does not order them (`unsettled_if_notice_no_condition`). The article names the notice as the event that gives the action its time, and before
it no year runs. Even then the reference is a slip that a court corrects from the act itself, not a second rule on her time limit.

**Modelling choices.** Situation: a person who recognised maternity or paternity and did not get the consent in time. Times are days from the day the person
learned of the birth; six months are 184 days at most and a year is 365 days at least, each against a collision. The child is well under 18. Conduct: the day of the action.
-/

namespace BihLaw.Findings.Bih2094

/-- A recognition for which the consent was not given in time. -/
structure Recognition where
  /-- of maternity, by a woman; otherwise of paternity, by a man -/
  maternity : Bool
  /-- the day the registrar's notice (čl. 65 st. 1) was received, if it was -/
  notice : Option Nat
  deriving DecidableEq, Repr

/-- The day the action is filed. -/
abbrev Filed := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- Within a year of the notice, if there was one. -/
def WithinYear (r : Recognition) (d : Filed) : Prop := ∃ n, r.notice = some n ∧ n ≤ d ∧ d ≤ n + 365

/-- Čl. 65 st. 2 as printed (quoted above). Condition encoded: none beyond the situation type (a recognition without the consent in time). Compliant: on maternity, the
action within six months of learning of the birth (čl. 74); on paternity, within a year of the notice (čl. 76 st. 2). -/
def byReference : Norm Recognition Filed :=
  { source := src "čl. 65 st. 2"
    scope := fun _ => True
    deontic := .duty fun r d => if r.maternity then d ≤ 184 else WithinYear r d }

/-- Čl. 73 (quoted above). Conditions encoded: maternity; the notice was received. Allows: the action within a year of the notice. -/
def yearFromNotice : Norm Recognition Filed :=
  { source := src "čl. 73"
    scope := fun r => r.maternity = true ∧ r.notice.isSome = true
    deontic := .permission WithinYear }

/-- A woman who knew of the birth from the first day gets the notice three years later. -/
def witness : Recognition := ⟨true, some 1095⟩

/-- As printed the two do collide: a month after the notice čl. 73 allows her action and the six months of čl. 74 are long over. -/
theorem collide : Collide yearFromNotice byReference witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, 1125, ⟨1095, rfl, by decide, by decide⟩,
    show ¬ (1125 ≤ 184) by decide⟩

/-- Čl. 73 is strictly narrower and prevails. -/
theorem settled : Settled yearFromNotice byReference :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, none⟩, trivial, fun k => Bool.noConfusion k.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict yearFromNotice byReference :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 65 st. 2 on maternity alone. -/
def byReferenceMaternity : Norm Recognition Filed :=
  { byReference with scope := fun r => r.maternity = true }

/-- Compared on maternity alone, čl. 73 is still the narrower rule: čl. 65 st. 2 opens the action before the notice too. -/
theorem settled_maternity_only : Settled yearFromNotice byReferenceMaternity :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, none⟩, rfl, fun k => Bool.noConfusion k.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 65 st. 2 with čl. 73 in the place of čl. 74. -/
def byReferenceIntended : Norm Recognition Filed :=
  { byReference with deontic := .duty WithinYear }

/-- Read as the evident slip, it allows what čl. 73 allows. -/
theorem no_collision_intended (r : Recognition) : ¬ Collide yearFromNotice byReferenceIntended r :=
  fun ⟨_, _, _, h, k⟩ => k h

/-! ## The reading not taken -/

/-- Čl. 73 with the notice only as the start of the time. -/
def yearNoCondition : Norm Recognition Filed :=
  { yearFromNotice with scope := fun r => r.maternity = true }

theorem unsettled_if_notice_no_condition :
    ¬ Settled yearNoCondition byReferenceMaternity ∧ ¬ Settled byReferenceMaternity yearNoCondition :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2094
