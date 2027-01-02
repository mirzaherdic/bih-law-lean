import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2446: unpaid leave of a BPK police officer to serve a prison sentence: up to six months (KU čl. 26 st. 1 tač. j, st. 2) vs at most 30 days in a calendar year (ZPS čl. 114)

Formalized in MH-2275.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more (čl. 71, 73), čl. 26:
* st. 1: 'Policijskom službeniku se može, na njegov pisani zahtjev, odobriti odsustvo sa rada bez naknade plaće - neplaćeno odsustvo u sljedećim slučajevima: …
  j) izdržavanje kazne zatvora koje za posljedicu ne prouzrokuje prestanak radnog odnosa.'
* st. 2: 'Odsustvo iz stava (1) ovog člana, može trajati do 30 dana u toku jedne kalendarske godine, osim u slučaju iz tačke j) kada se neplaćeno odsustvo može odobriti najduže šest
  mjeseci. Pravo se ostvaruje donošenjem rješenja od strane policijskog komesara.'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"), 
* čl. 114: 'Na zahtjev policijskog službenika policijski komesar može odobriti neplaćeno odsustvo u periodu od najduže 30 dana u jednoj kalendarskoj godini.'
* čl. 136 tač. i: the employment ends 'kada mu je za krivično djelo izrečena pravosnažna kazna zatvora, osim kada mu je za krivična djela iz oblasti bezbjednosti saobraćaja izrečena
  pravosnažna kazna zatvora u trajanju do 6 mjeseci'.
* čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih odnosa primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom.'

The reading the proof rests on: čl. 114 covers leave to serve a sentence, so čl. 108 does not let the agreement in. An inference; the other reading is `no_collision_if_law_silent`.
* For it: čl. 114 names no ground and limits every unpaid leave at the officer's request; KU čl. 26 treats tač. j as one of ten cases of that same leave, asked for in the same way
  and approved by the same commissioner; ZPS čl. 136 tač. i keeps the employment during sentences of up to six months, so the law knew the case and gave it no longer leave.
* Against it: whoever is called to serve a sentence does not choose the absence, and the law says nothing on how it is to be treated.

Modelling choices.
* Situation: a written request while KU applies; the sentence (traffic offence or not, its days); the unpaid leave already used in the calendar year.
* Conduct: the calendar days, all in that year, which the commissioner approves now.
* Six months are counted as 181 days, the fewest that six months in a row can have. The witness is far below it.

Priority (`docs/method/conflicts--pay-and-collective-agreements.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108 names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the case out of the agreement,
  nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act and settles nothing against a law.
-/

namespace BihLaw.Findings.Bih2446

open BihLaw BihLaw.Patterns

/-- A police officer who asks for unpaid leave. -/
structure Request where
  /-- 'na njegov pisani zahtjev' -/
  writtenRequest : Bool
  /-- the ground is serving a prison sentence -/
  servesSentence : Bool
  /-- the offence is 'iz oblasti bezbjednosti saobraćaja' -/
  trafficOffence : Bool
  /-- length of the final sentence, in days -/
  sentenceDays : Nat
  /-- unpaid leave already used this calendar year, in days -/
  used : Nat
  deriving DecidableEq, Repr

/-- ZPS čl. 136 tač. i: the sentence does not end the employment. -/
def Request.keepsJob (r : Request) : Prop := r.trafficOffence = true ∧ r.sentenceDays ≤ 181

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 26 st. 1 tač. j, st. 2 (quoted above).

Conditions: a written request; serving a prison sentence; one that does not end the employment. Allowed: approving up to six months. -/
def agreement : Norm Request (Qty .calendarDay) :=
  { source := kuSource "čl. 26 st. 1 tač. j, st. 2"
    enacted := 20260204
    scope := fun r => r.writtenRequest = true ∧ r.servesSentence = true ∧ r.keepsJob
    deontic := .permission fun _ c => c.val ≤ 181 }

/-- ZPS čl. 114 (quoted above).

Condition: the officer's request, whatever its ground. Compliant: the year's total does not pass 30 days; nothing may be approved once they are used. -/
def law : Norm Request (Qty .calendarDay) :=
  { source := zpsSource "čl. 114"
    enacted := 20191113
    scope := fun r => r.writtenRequest = true
    deontic := .duty fun r c => c.val = 0 ∨ r.used + c.val ≤ 30 }

/-- A final sentence of 90 days for a traffic offence; no unpaid leave used this year. 90 days are also not 'duže od tri mjeseca' (FBiH Zakon o radu čl. 94 tač. h). -/
def witness : Request := { writtenRequest := true, servesSentence := true, trafficOffence := true, sentenceDays := 90, used := 0 }

theorem witness_keeps_job : witness.keepsJob := ⟨rfl, by decide⟩

/-- An officer sentenced to 90 days of prison for a traffic offence keeps the job and asks for unpaid leave for those 90 days, all in one calendar year: the agreement lets the
commissioner approve them, the law at most 30. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, witness_keeps_job⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨90⟩, by show 90 ≤ 181; omega, by show ¬ (90 = 0 ∨ 0 + 90 ≤ 30); omega⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: leave that keeps the year's total within 30 days is approved under both, so a short sentence, or one split between two years, can fit. -/
theorem both_allow_thirty (r : Request) (c : Qty .calendarDay) (h : r.used + c.val ≤ 30) : c.val ≤ 181 ∧ (c.val = 0 ∨ r.used + c.val ≤ 30) :=
  ⟨by omega, Or.inr h⟩

/-- Control: for any other offence the employment ends and the agreement's rule has no case. -/
theorem no_collision_other_offence (r : Request) (h : r.trafficOffence = false) : ¬ Collide agreement law r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

/-- Control, the other reading of ZPS čl. 114: it is about leave at the officer's own wish and says nothing on serving a sentence. -/
def lawSilent : Norm Request (Qty .calendarDay) :=
  { law with scope := fun r => r.writtenRequest = true ∧ r.servesSentence = false }

theorem no_collision_if_law_silent (r : Request) : ¬ Collide agreement lawSilent r :=
  fun hc => Bool.noConfusion (hc.2.1.1.2.symm.trans hc.1.1.2.1)

/-- Control, ZPS čl. 114 read as a mere power for the first 30 days and not as a limit. -/
def lawPowerOnly : Norm Request (Qty .calendarDay) :=
  { law with deontic := .permission fun r c => r.used + c.val ≤ 30 }

theorem no_collision_if_power_only (r : Request) : ¬ Collide agreement lawPowerOnly r := fun h => h.2.2

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Request (Qty .calendarDay) :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2446
