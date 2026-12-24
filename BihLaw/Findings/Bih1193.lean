import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1193: the price of the master craftsman's exam in Županija Zapadnohercegovačka: fixed by the institution that organises it, with the cantonal Ministry's consent (Zakon o obrazovanju odraslih čl. 23 st. 7) vs by the federal minister on the proposal of the Chamber of Crafts (FBiH Zakon o obrtu i srodnim djelatnostima čl. 44 st. 2)

Formalized in MH-945.

The norms.
* Cantonal (17/15) čl. 23 st. 7: 'Visinu troškova polaganja majstorskog ispita utvrđuje ustanova koja organizira polaganje, uz
  suglasnost Ministarstva.'
* Federal (75/21) čl. 44 st. 2: 'Ministar rješenjem na prijedlog Komore utvrđuje cijenu polaganja majstorskog ispita.' The
  Ministar is the federal minister of development, entrepreneurship and crafts (čl. 4 st. 4).

One exam. Federal čl. 43 st. 1 has it taken before a commission founded by a secondary vocational school or 'ustanova za
obrazovanje odraslih u skladu sa važećim propisima iz oblasti odgoja i obrazovanja'; cantonal čl. 23 st. 4 has it organised by
an institution approved for it. The federal reference to education law concerns who may found the commission, not the price.
The federal law itself leaves the cantons a part: the programme (čl. 42 st. 1) and a share in the supervision (čl. 44 st. 3).
The price is not among them, and čl. 85 st. 2 speaks of one 'Rješenje o cijeni polaganja majstorskog ispita'.

One amount. 'Visina troškova' is what the candidate pays: cantonal čl. 23 st. 6 has 'troškove polaganja' borne by the
candidate or the employer, and čl. 30 st. 2 of the same law writes 'Visinu troškova, odnosno cijene pisanog i usmenog dijela
ispita'. Federal čl. 44 st. 1 likewise has 'troškove majstorskog ispita' borne by the candidate and st. 2 fixes the 'cijenu'.

So one decision, the price of one exam, is given to two bodies, as in BIH-0459 (a fee); not two rulebooks each under its
own law, as in BIH-0923. `conflict` proves it on who fixes the price. `conflict_amount` proves it on the amount charged,
once both have fixed one and the amounts differ; where they are equal the candidate is not harmed (`no_clash_equal_amounts`).

Priority. Cantonal čl. 40 st. 2: 'U slučaju sukoba odredbi ovoga zakona i drugog zakona, primijenit će se odredbe ovog
zakona.' It is given as `overrides`, which works only within one legal order: a cantonal law cannot put itself above a
federal one. The federal law is later but of another order, so *lex posterior* does not apply. Education is a
cantonal competence (FBiH Constitution čl. III.4 tač. b); which level may regulate this exam is a constitutional question not
decided here, and no `outranks` is set. Whether the federal minister has issued the decision was not established.
-/

namespace BihLaw.Findings.Bih1193

/-- The exams of cantonal čl. 23 st. 1. -/
inductive Exam where
  /-- 'pomoćnički ispit' -/
  | assistant
  /-- 'majstorski ispit' -/
  | master
  /-- 'ispit o stručnoj osposobljenosti za obavljanje vezanih obrta' -/
  | relatedCraft
  deriving DecidableEq, Repr

inductive Body where
  /-- 'ustanova koja organizira polaganje' -/
  | institution
  /-- The Ministry of education of the Županija. -/
  | cantonalMinistry
  | federalMinister
  /-- 'Obrtnička komora Federacije Bosne i Hercegovine' -/
  | chamber
  | none
  deriving DecidableEq, Repr

/-- An exam an approved institution of the Županija organises, and the amounts (in fening) the two bodies have fixed for it,
if they have. A master's exam here is one of federal čl. 42 and 43: for a craft for which it is provided, before a
commission of a school or an institution for adult education, and begun after the federal law entered into force
(procedures begun before end under the earlier rules, čl. 83; MH-1242). -/
structure Case where
  exam : Exam
  institutionAmount : Option Nat
  federalAmount : Option Nat
  deriving DecidableEq, Repr

/-- The act that fixes the price of the exam. -/
structure PriceAct where
  fixedBy : Body
  proposedBy : Body
  consentBy : Body
  deriving DecidableEq, Repr

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := "čl. 23 st. 7" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article := "čl. 44 st. 2" }

/-- Cantonal čl. 23 st. 7 (quoted above). Condition: the master's exam. Compliant: the organising institution fixes the
price, with the cantonal Ministry's consent. -/
def cantonalPrice : Norm Case PriceAct :=
  { source := cantonSource
    enacted := 20150724
    scope := fun s => s.exam = .master
    overrides := fun _ => True
    deontic := .duty fun _ a => a.fixedBy = .institution ∧ a.consentBy = .cantonalMinistry }

/-- Federal čl. 44 st. 2 (quoted above). Condition: the master's exam. Compliant: the federal minister fixes the price on
the Chamber's proposal. -/
def federalPrice : Norm Case PriceAct :=
  { source := fbihSource
    enacted := 20210930
    scope := fun s => s.exam = .master
    deontic := .duty fun _ a => a.fixedBy = .federalMinister ∧ a.proposedBy = .chamber }

/-- Every master's exam in the Županija. -/
theorem collide_of (s : Case) (h : s.exam = .master) : Collide cantonalPrice federalPrice s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro a ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  exact Body.noConfusion (h1.symm.trans h2)

/-- Witness: a master's exam an institution in Široki Brijeg organises. The institution has fixed 700 KM with the
Ministry's consent and the federal minister 500 KM (assumed figures; `conflict` does not use them). -/
def witness : Case := { exam := .master, institutionAmount := some 70000, federalAmount := some 50000 }

/-- The price of the witness's exam is to be fixed by the institution under the cantonal law and by the federal minister under
the federal law. One price is fixed by one body. Two legal orders, neither defers: genuine. -/
theorem conflict : GenuineConflict cantonalPrice federalPrice :=
  ⟨witness, collide_of witness rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The amount charged -/

/-- What cantonal čl. 23 st. 7 asks of the institution once it has fixed the price: to charge it. -/
def chargeCantonal : Norm Case Nat :=
  { source := cantonSource
    enacted := 20150724
    scope := fun s => s.exam = .master ∧ s.institutionAmount.isSome = true
    overrides := fun _ => True
    deontic := .duty fun s paid => s.institutionAmount = some paid }

/-- What federal čl. 44 st. 2 asks of the institution once the minister has fixed the price: to charge it. -/
def chargeFederal : Norm Case Nat :=
  { source := fbihSource
    enacted := 20210930
    scope := fun s => s.exam = .master ∧ s.federalAmount.isSome = true
    deontic := .duty fun s paid => s.federalAmount = some paid }

/-- 700 KM and 500 KM cannot both be the amount charged. -/
theorem conflict_amount : GenuineConflict chargeCantonal chargeFederal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro paid ⟨h1, h2⟩
  have e1 : (70000 : Nat) = paid := Option.some.inj h1
  have e2 : (50000 : Nat) = paid := Option.some.inj h2
  omega

/-- Control: where both have fixed the same amount, charging it honours both. -/
theorem no_clash_equal_amounts (s : Case) (n : Nat) (h1 : s.institutionAmount = some n) (h2 : s.federalAmount = some n) :
    ¬ Collide chargeCantonal chargeFederal s :=
  fun ⟨_, _, h⟩ => h n ⟨h1, h2⟩

/-- Control: the other exams of cantonal čl. 23 st. 1 are outside both norms. -/
theorem no_collision_other_exam (s : Case) (h : s.exam ≠ .master) : ¬ Collide cantonalPrice federalPrice s :=
  fun hc => h hc.1.1

end BihLaw.Findings.Bih1193
