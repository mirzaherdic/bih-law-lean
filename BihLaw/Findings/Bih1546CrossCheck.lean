import BihLaw.Defeasible

/-!
# BIH-1546, cross-check (MH-1419)

Second formalization, written without reading `BihLaw.Findings.Bih1546` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1419 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 37 st. 1: "U slučaju prekovremenog rada, noćnog rada, … policijski službenik ima pravo na naknadu srazmjerno vremenu
  trajanja tog rada, uvećanu: a) za prekovremeni rad 50%, b) za noćni rad između 22,00 sata uveče i 06,00 sati ujutro idućeg dana 35%,
  c) za rad u dane sedmičnog odmora 35% … d) za rad u dane državnih praznika 50%." St. 2: "Uvećanja iz stava (1) ovog člana se međusobno
  ne isključuju."
* Law of 2006, čl. 90: "Osnovna plaća policijskog službenika koji radi prekovremeno uvećat će se za: a) 40% ukoliko je prekovremeni rad
  bio u periodu između 22 sata i 7 sati, b) 30% ukoliko je prekovremeni rad bio u periodu između 7 sati i 22 sata."

**Reading.** Overtime is work ordered as such (law of 2018 čl. 96 st. 1); hours beyond the monthly fund without that order give free hours
(čl. 94 st. 3). The type speaks of one hour of overtime on an ordinary working day: on days of weekly rest and state holidays the
agreement adds more, and the law of 2006 has no rule, so those hours are left out for both norms. The hour from 6 to 7 is night for the law
only. The bases differ as well (agreement čl. 37 st. 3: basic salary with the supplement of čl. 30; law: basic salary), which widens
the gap; only the percentages are compared. Čl. 95 of the law of 2006 lets the Government set by bylaw the 'kriterije, uvjete i iznose' of
the compensations of this section: that executes čl. 90 and does not replace the percentages the law itself fixes.

**Why the old law still applies.** Law of 2018, čl. 133 st. 2: "odredbe Poglavlja VI - PRIMANJA POLICIJSKIH SLUŽBENIKA, od člana 84.
do člana 96. … će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo".
The corpus records no such pay law; its absence is a condition of the law's norm.

**Conduct.** A number: by how many percent the pay for the hour is increased.

**Priority.**
* Čl. 93 of the law of 2018: collective agreements "primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim
  zakonom". The law does not give way to the agreement. Čl. 133 st. 2 is a provision of that law, so what it keeps is determined by it.
* Agreement čl. 3 st. 3: "Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima
  koji definišu radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo." It makes
  the agreement give way where a regulation gives more. Where the agreement gives more, a clause of the lower act cannot
  set the law aside.
* Zakon o radu FBiH čl. 19 st. 3 (the most favourable right) speaks of a right regulated by 'ovim zakonom, kolektivnim ugovorom,
  pravilnikom o radu ili ugovorom o radu': it names no other law. Čl. 141 st. 1 wants the agreement 'u skladu sa zakonom i drugim
  propisima'.

-/

namespace BihLaw.Findings.Bih1546CrossCheck

open BihLaw

/-- The time of the day in which an hour of overtime falls, cut where either text cuts it. -/
inductive Period where
  /-- from 7 to 22 -/
  | day
  /-- from 22 to 6 -/
  | night
  /-- from 6 to 7 -/
  | early
  deriving DecidableEq, Repr

/-- An hour worked on a working day that is neither the officer's weekly rest nor a state holiday. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of Kanton Sarajevo (law of 2018 čl. 2 st. 1 and 2; agreement čl. 1 and 2) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 1. 2026 to 31. 12. 2027 (čl. 81; at most three months longer, čl. 74 st. 2) -/
  agreementApplied : Bool
  /-- the Zakon o platama i naknadama policijskih službenika Kantona Sarajevo has been adopted (law of 2018 čl. 133 st. 2) -/
  payLawAdopted : Bool
  /-- the hour is overtime, ordered by a decision (law of 2018 čl. 96 st. 1) -/
  overtime : Bool
  period : Period
  deriving DecidableEq, Repr

/-- The collective agreement of the police of Kanton Sarajevo. The corpus gives it the rank `bylaw`: the schema has none for an
agreement, and Zakon o radu čl. 141 st. 1 wants it 'u skladu sa zakonom i drugim propisima', so it stands below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26"
    article := article }

/-- The pay chapter (čl. 84–96) of the law of 2006, kept in application by čl. 133 st. 2 of the law of 2018 (38/18). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08"
    article := article }

/-- 50% for overtime, with 35% more for night work between 22 and 6 (st. 2: the increases are added). -/
def agreementIncrease (s : Situation) : Nat :=
  match s.period with
  | .night => 50 + 35
  | .day | .early => 50

/-- 40% between 22 and 7, 30% between 7 and 22. -/
def lawIncrease (s : Situation) : Nat :=
  match s.period with
  | .night | .early => 40
  | .day => 30

/-- Agreement čl. 37 st. 1 tač. a (with tač. b) and st. 2. Exception, čl. 3 st. 3: the law would give more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 37 st. 1 tač. a, st. 2"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧ s.overtime = true
  exceptions := [⟨kuSource "čl. 3 st. 3", fun s => agreementIncrease s < lawIncrease s⟩]
  deontic := .duty fun s c => c = agreementIncrease s

/-- Law of 2006 čl. 90, kept by čl. 133 st. 2 of the law of 2018. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 90 tač. a, b"
  scope s := s.officer = true ∧ s.payLawAdopted = false ∧ s.overtime = true
  deontic := .duty fun s c => c = lawIncrease s

theorem law_lt_agreement (s : Situation) : lawIncrease s < agreementIncrease s := by
  unfold lawIncrease agreementIncrease
  cases s.period <;> decide

/-- The two collide at every hour of overtime both govern. -/
theorem conflict_at (s : Situation) (ha : agreement.scope s) (hl : law.scope s) : GenuineConflictAt agreement law s := by
  have hlt := law_lt_agreement s
  refine ⟨⟨⟨ha, ?_⟩, ⟨hl, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    exact Nat.lt_asymm hlt
  · intro e he; cases he
  · intro c h
    have h₁ : c = agreementIncrease s := h.1
    have h₂ : c = lawIncrease s := h.2
    omega

/-- An hour of ordered overtime on a weekday afternoon in 2026: 50% under the agreement, 30% under the law. The hour is paid with one
increase, and a law and an act below it are not reconciled by speciality or date. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, false, true, .day⟩, conflict_at _ ⟨rfl, rfl, rfl⟩ ⟨rfl, rfl, rfl⟩⟩

end BihLaw.Findings.Bih1546CrossCheck
