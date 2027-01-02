import BihLaw.Defeasible

/-!
# BIH-4417: closed home in Kanton 10 with more than ten residents left: the ministry takes over the building and equipment without compensation (Zakon o socijalnoj skrbi čl. 117 st. 4) vs ownership may be taken or limited in the public interest with compensation (FBiH Zakon o stvarnim pravima čl. 20)

Formalized in MH-3758.

K: Kanton 10, Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23 (in force 5. 4. 1998, čl. 242). F: FBiH Zakon o stvarnim pravima, Službene novine Federacije BiH 66/13,
100/13, 32/19 (published 28. 8. 2013, in force on the eighth day, 5. 9. 2013, čl. 374).

* K čl. 115 st. 1: a company, an association or another person may found a home.
* K čl. 117 st. 1: the founder tells the ministry and the residents at least six months before the decision to close. St. 2, 3: within that time it finds the residents another place. St. 4: 'Ako je po
  isteku roka iz stavka 1. ovoga članka u domu socijalne skrbi još uvijek smješteno više od 10 korisnika objekt i opremu preuzima, bez naknade osnivaču, Ministarstvo nadležno za poslove socijalne
  skrbi koje će skrbiti o korisnicima dok se njihov smještaj ne riješi na drugi [način], a najdulje do 6 mjeseci.'
* F čl. 20: 'Pravo vlasništva može u javnom interesu biti oduzeto ili ograničeno uz naknadu, u skladu sa zakonom.'
* F čl. 17 st. 1: ownership is the power to possess the thing, use it and dispose of it, and to exclude everybody else.

**How the takeover is read.**
1. *A limitation of ownership.* For up to six months the ministry has the building and the equipment in place of the owner, who can neither use them nor shut others out (F čl. 17 st. 1).
2. *In the public interest.* K čl. 3 st. 1 calls social care 'djelatnost od posebnog interesa za Županiju', and the takeover serves the care of the residents. An inference: st. 4 does not use the words.
   If it only made good the founder's own duty of st. 2 and 3, F čl. 20 would not speak of it (`no_collision_if_founders_duty`).
3. *'bez naknade osnivaču'* settles the matter: the takeover is unpaid. If the words only denied a claim under this law and left payment on another ground open, paying would honour both
   (`no_conflict_if_only_no_claim`).
4. *'u skladu sa zakonom'* (F čl. 20) leaves the grounds, the procedure and the measure of the compensation to a law. It is not read as leaving open whether there is any: then 'uz naknadu' would say
   nothing. F says so expressly only for 'dobra od općeg interesa' (čl. 8 st. 4: 'Posebnim zakonom se propisuje da li vlasnici … imaju pravo na naknadu'), things a special law has given that quality
   (čl. 8 st. 1), which K does not do for homes; and čl. 8 st. 5 gives compensation to an owner who, for the interests of a canton, bears a heavier sacrifice than other owners. An inference: on the
   other reading the pair is settled for the cantonal law (`settled_if_law_decides`).

Modelling choices.
* `foundersProperty`: building and equipment belong to the founder and are not the canton's (K čl. 115 st. 3 knows homes in the canton's building). If a third person owns them, st. 4 says nothing on
  compensation to that owner, and the pair is not claimed (`no_collision_if_not_founders`).
* F čl. 18 st. 2 (an owner bears an intervention needed to avert much greater immediate harm) is not this case: a takeover for months, with a law of its own.
* The FBiH law on expropriation is not in the corpus and was not read.

**Priority.** Two legal orders, no clause of either (apart from the reading under 4).
-/

namespace BihLaw.Findings.Bih4417

open BihLaw

/-- A home whose founder wants to close it. -/
structure Case where
  /-- a home of a person of čl. 115 (not the canton) -/
  privateHome : Bool
  /-- full months since the notice of the closing -/
  monthsSinceNotice : Nat
  residentsLeft : Nat
  /-- building and equipment belong to the founder -/
  foundersProperty : Bool
  /-- the takeover serves the public interest, and not only the founder's own duty towards the residents -/
  publicInterest : Bool

/-- What the ministry does. -/
structure Measure where
  takesOver : Bool
  /-- the founder is compensated for it -/
  compensates : Bool

/-- K čl. 117 st. 4. Conditions: a home of čl. 115; the six months of st. 1 over; more than ten residents left. Compliant: the ministry takes over building and equipment, without compensation. -/
def takeover : Norm Case Measure :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
                gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 117 st. 4" }
    enacted := 19980405
    scope := fun c => c.privateHome = true ∧ 6 ≤ c.monthsSinceNotice ∧ 10 < c.residentsLeft
    deontic := .duty fun _ m => m.takesOver = true ∧ m.compensates = false }

/-- F čl. 20. Conditions: the founder's property; a measure in the public interest. Compliant: it is taken or limited only with compensation. -/
def withCompensation : Norm Case Measure :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o stvarnim pravima",
                gazette := "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 20" }
    enacted := 20130905
    scope := fun c => c.foundersProperty = true ∧ c.publicInterest = true
    deontic := .duty fun _ m => m.takesOver = true → m.compensates = true }

/-- A company's home, six months after the notice, with twelve residents. -/
def witness : Case := ⟨true, 6, 12, true, true⟩

/-- The witness in words: a company gives notice that it closes its home, in its own building. Six months later twelve residents are still there. Čl. 117 st. 4 has the ministry take over building and
equipment without compensation; F čl. 20 lets ownership be limited in the public interest only with compensation. -/
theorem conflict : GenuineConflict takeover withCompensation :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨⟨h1, h2⟩, h3⟩ => Bool.false_ne_true (h2.symm.trans (h3 h1))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where nothing collides, and the readings not taken -/

/-- Ten residents or fewer: no takeover is ordered. -/
theorem no_takeover_up_to_ten (c : Case) (h : c.residentsLeft ≤ 10) : ¬ takeover.applies c :=
  fun ha => Nat.not_lt.2 h ha.1.2.2

/-- The takeover only makes good the founder's own duty of st. 2 and 3: F čl. 20 does not speak of it. -/
theorem no_collision_if_founders_duty (c : Case) (h : c.publicInterest = false) : ¬ Collide takeover withCompensation c :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (h.symm.trans hb.1.2)

/-- The property is not the founder's. -/
theorem no_collision_if_not_founders (c : Case) (h : c.foundersProperty = false) : ¬ Collide takeover withCompensation c :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (h.symm.trans hb.1.1)

/-- 'bez naknade osnivaču' read as denying only a claim under this law. -/
def takeoverNoClaim : Norm Case Measure :=
  { takeover with deontic := .duty fun _ m => m.takesOver = true }

/-- Then a takeover with compensation on another ground honours both. -/
theorem no_conflict_if_only_no_claim : ¬ GenuineConflict takeoverNoClaim withCompensation :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, fun _ => rfl⟩

/-- 'u skladu sa zakonom' read as leaving to a law whether there is compensation at all. -/
def compensationIfLawSaysSo : Norm Case Measure :=
  { withCompensation with yields := fun src => src = takeover.source }

/-- Then the cantonal law prevails and the pair is no defect. -/
theorem settled_if_law_decides : Settled takeover compensationIfLawSaysSo := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  have hj : ¬ SameOrder compensationIfLawSaysSo takeover := fun h => Jurisdiction.noConfusion h
  intro β hp
  cases β with
  | specialis => exact hj hp.1
  | posterior => exact hj hp.1
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hj h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih4417
