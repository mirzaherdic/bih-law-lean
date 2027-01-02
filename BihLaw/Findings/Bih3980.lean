import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3980: secondary school employee in Unsko-sanski kanton serving up to three months of prison: employment rights rest (Zakon o srednjem obrazovanju čl. 137 st. 4) vs the school must end the employment after a final conviction (čl. 135 st. 7)

Formalized in MH-3213. Act: Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25).

* čl. 135 st. 5: 'U slučaju kada je protiv lica iz stava (1) ovog člana potvrđena optužnica za krivična djela za koja se odredbama važećeg Krivičnog
  zakona Federacije Bosne i Hercegovine, a posebno za krivična djela protiv braka, porodice i mladeži te sve vidove teških krivičnih djela, kao i djela
  za koje se može izreći kazna zatvora u trajanju od tri mjeseca i više, škola je obavezna donijeti odluku o suspenziji tih lica do okončanja krivičnog
  postupka.' (st. 1: 'Nosioci rukovodnih pozicija …, nastavno, stručno i drugo osoblje')
* čl. 135 st. 7: 'Licima iz stava (5) ovog člana kojima je izrečena osuđujuća pravosnažna presuda ili mjera zbog počinjenog jednog ili više krivičnih djela
  iz stava (5) ovog člana škola je obavezna donijeti rješenje o prestanku radnog odnosa'.
* čl. 137 st. 4: 'Uposlenicima koji izdržavaju kaznu zatvora do tri mjeseca, za vrijeme trajanja izdržavanja kazne zatvora, prava iz radnog odnosa
  miruju.' st. 5: a decision on it within 15 days from the circumstances that are its reason.

**Two questions the text leaves open decide the result**, so both answers are proved.
* *When must the school end the employment?* st. 7 names no day. Read as due once the judgment is final (`.atOnce`): the suspension of st. 5 lasts only
  'do okončanja krivičnog postupka', and st. 7 says what follows. If the school could wait until the sentence is served (`.noLimit`), it
  could let the rights rest first and end the employment later (`no_collision_if_it_may_wait`).
* *Whose offences are meant?* st. 5 is broken as printed but names only the Krivični zakon of the Federation (`.federalCode`), where čl. 142 st. 9 and
  čl. 145, 151 and 154 of the same law name the code of BiH beside it. Then a sentence under another code falls under čl. 137 st. 4 alone, a fine
  under čl. 135 st. 7 alone: the conditions cross. If its last words ('kao i djela za koje se može izreći') take in the offences of every code
  (`.anyCode`), every case of čl. 137 st. 4 is a case of čl. 135 st. 7, the narrower rule prevails and the rights rest (`rest_settled_if_any_code`).
  That result would end the employment of a teacher who was fined and keep that of one who is in prison.

**Modelling.** Of the three groups in čl. 135 st. 5 only the last is modelled (offences punishable by three months of prison or more), as in BIH-2659. That everyone
serving prison was indicted and finally convicted of an offence punishable by three months or more is a fact built into the situation (`facts`), for both
norms alike: the lowest greatest sentence found in the Krivični zakon of the Federation is three months (čl. 236 st. 2, čl. 307 st. 3). Sentences are in whole
months. čl. 137 st. 4 speaks of 'uposlenici': once the employment has ended nothing is left to rest (`no_collision_once_ended`). The
FBiH Zakon o radu čl. 94 tač. h, which ends the contract on beginning a sentence of more than three months, applies only where this law says nothing else (čl. 137
st. 2) and orders neither norm.
-/

namespace BihLaw.Findings.Bih3980

inductive Code where
  | federation
  | other
  deriving DecidableEq, Repr

structure Employee where
  /-- The employment has not ended. -/
  employed : Bool
  /-- The indictment was confirmed. -/
  indicted : Bool
  convicted : Bool
  code : Code
  /-- The greatest prison sentence the code lays down for the offence, in months. -/
  maxMonths : Nat
  /-- The prison sentence being served, in months; 0 when none is. -/
  servingMonths : Nat
  facts : servingMonths ≠ 0 → indicted = true ∧ convicted = true ∧ 3 ≤ maxMonths

inductive Status where
  | active
  | resting
  | ended
  deriving DecidableEq, Repr

/-- What the school does. -/
structure Course where
  /-- The employment while the sentence is being served. -/
  whileServing : Status
  /-- The employment is ended afterwards at the latest. -/
  endedLater : Bool
  deriving Repr

inductive Timing where
  | atOnce
  | noLimit
  deriving DecidableEq, Repr

inductive CodeReading where
  | federalCode
  | anyCode
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article }

/-- čl. 135 st. 7 with st. 5 and 1, quoted above. Conditions: an employee, a confirmed indictment and a final conviction for an offence punishable by three
months of prison or more, under the code the reading takes. Compliant: the employment is ended. -/
def endEmployment (t : Timing) (r : CodeReading) : Norm Employee Course :=
  { source := src "čl. 135 st. 7"
    enacted := 20260101
    scope := fun s => s.employed = true ∧ s.indicted = true ∧ s.convicted = true ∧ 3 ≤ s.maxMonths ∧
      (r = .anyCode ∨ s.code = .federation)
    deontic := .duty fun _ c => c.whileServing = .ended ∨ (t = .noLimit ∧ c.endedLater = true) }

/-- čl. 137 st. 4 and 5, quoted above. Conditions: an employee who is serving a prison sentence of up to three months. Compliant: the rights rest while it
is served. -/
def rest : Norm Employee Course :=
  { source := src "čl. 137 st. 4"
    enacted := 20260101
    scope := fun s => s.employed = true ∧ s.servingMonths ≠ 0 ∧ s.servingMonths ≤ 3
    deontic := .duty fun _ c => c.whileServing = .resting }

/-- A teacher, indicted and finally sentenced to two months of prison for theft (Krivični zakon čl. 286 st. 1, up to three years), begins to serve the
sentence; the school has not yet ended the employment. -/
def witness : Employee :=
  { employed := true, indicted := true, convicted := true, code := .federation, maxMonths := 36, servingMonths := 2,
    facts := by decide }

/-- A teacher fined for the same offence: čl. 135 st. 7 only. -/
def fined : Employee := { witness with servingMonths := 0, facts := by decide }

/-- A teacher serving two months under the code of another legal order: čl. 137 st. 4 only. -/
def otherCode : Employee := { witness with code := .other }

theorem collide (r : CodeReading) : Collide (endEmployment .atOnce r) rest witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rcases h1 with h1 | ⟨h1, _⟩
  · exact Status.noConfusion (h1.symm.trans h2)
  · exact Timing.noConfusion h1

/-- Čl. 135 st. 7 orders the school to end the witness's employment, čl. 137 st. 4 and 5 to let it rest while the sentence is served. One act, crossing
conditions (`fined`, `otherCode`), no clause on priority. Rests on the readings `.atOnce` and `.federalCode`. -/
theorem conflict : GenuineConflict (endEmployment .atOnce .federalCode) rest :=
  ⟨witness, collide _,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := fined) ⟨rfl, rfl, rfl, by decide, Or.inr rfl⟩ (fun h => h.2.1 rfl))
      (not_moreSpecific_of (t := otherCode) ⟨rfl, by decide, by decide⟩ (fun h => by
        rcases h.2.2.2.2 with h | h
        · exact CodeReading.noConfusion h
        · exact Code.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if the school may wait, the rights rest during the sentence and the employment ends afterwards. -/
theorem no_collision_if_it_may_wait (r : CodeReading) (s : Employee) : ¬ Collide (endEmployment .noLimit r) rest s :=
  fun h => h.2.2 { whileServing := .resting, endedLater := true } ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩

/-- Control: if čl. 135 st. 5 takes in the offences of every code, čl. 137 st. 4 is strictly narrower and prevails. -/
theorem rest_settled_if_any_code (t : Timing) : Settled rest (endEmployment t .anyCode) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨h.1, (s.facts h.2.1).1, (s.facts h.2.1).2.1, (s.facts h.2.1).2.2, Or.inl rfl⟩,
      fined, ⟨rfl, rfl, rfl, by decide, Or.inl rfl⟩, fun h => h.2.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: once the employment has ended, čl. 137 st. 4 has no 'uposlenik' to speak of. -/
theorem no_collision_once_ended (t : Timing) (r : CodeReading) (s : Employee) (h : s.employed = false) :
    ¬ Collide (endEmployment t r) rest s :=
  fun ⟨_, h2, _⟩ => Bool.noConfusion (h.symm.trans h2.1.1)

end BihLaw.Findings.Bih3980
