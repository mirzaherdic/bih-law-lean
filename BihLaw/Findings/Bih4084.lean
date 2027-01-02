import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4084 (rejected): the fee of a learner aged 17 in adult training at a secondary vocational school in Brčko: may not bear the cost (Zakon o obrazovanju odraslih čl. 57 st. 4) and trainees are charged a fee (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 2)

Formalized in MH-3553.

* District law (50/18) čl. 57 st. 4: 'Lica mlađa od 18 godina ne mogu biti nosioci troškova programa obrazovanja izuzev u slučajevima
  propisanim ovim zakonom.' No provision of the act names such a case. St. 3: the costs are borne by 'polaznici programa obrazovanja,
  poslodavci, zavod, odnosno službe za zapošljavanje ili druga zainteresovana pravna i fizička lica'. Čl. 2 tač. p: adults are also
  persons over 17 who are being educated.
* Framework law (63/08) čl. 21 st. 2: 'Polaznicima obuke za odrasle naplaćuje se naknada za obuku. Visinu naknade utvrđuje i donosi
  školski odbor, uz saglasnost nadležnog ministarstva za obrazovanje.'

**Two questions, not one.** The framework has the school charge a fee for the training: the training is not free. It does not say that
the trainee must bear it out of their own means, and forbids nobody to bear it for them. The District law says who may bear it. The
conduct therefore has two parts, whether the fee is charged and who bears it. A fee charged for the trainee's place and borne by a
parent, an employer or the employment service honours both (`honours_both`). That a debt may be met by another is the general rule (Zakon
o obligacionim odnosima čl. 296 st. 1, in the District too: 'Obavezu može ispuniti ne samo dužnik nego i treće lice'), and District čl. 57
st. 3 names those who may. The pair inside the District law was rejected on the same ground (BIH-0378).

This is an inference. Were 'polaznicima … naplaćuje se' a duty to make the trainee bear the fee, the two would collide, between two legal
orders (`genuine_if_trainee_must_bear`).
-/

namespace BihLaw.Findings.Bih4084

/-- A person in a training for adults in the District. -/
structure Trainee where
  /-- Training for adults at a secondary vocational school (framework čl. 2 tač. b, čl. 21 st. 1, 2). -/
  atVocationalSchool : Bool
  /-- Age in completed years; over 17 to be an adult in the sense of District čl. 2 tač. p, unless without primary education. -/
  age : Nat
  deriving Repr

inductive Bearer where
  | trainee
  /-- Another bearer of District čl. 57 st. 3: a parent, an employer, the employment service. -/
  | other
  deriving DecidableEq, Repr

structure Payment where
  /-- The school charges the fee its board has fixed. -/
  charged : Bool
  bearer : Bearer
  deriving Repr

def districtSource : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 50/18",
    article := "čl. 57 st. 4" }

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08",
    article := "čl. 21 st. 2" }

/-- District čl. 57 st. 4 (quoted above). Conditions: a person under 18. Compliant: that person does not bear the cost. -/
def minorBearsNothing : Norm Trainee Payment :=
  { source := districtSource
    scope := fun t => t.age < 18
    deontic := .duty fun _ p => p.bearer ≠ .trainee }

/-- Framework čl. 21 st. 2 (quoted above). Conditions: a trainee in adult training at a vocational school. Compliant: the fee is
charged, whoever bears it. -/
def feeIsCharged : Norm Trainee Payment :=
  { source := frameworkSource
    scope := fun t => t.atVocationalSchool = true
    deontic := .duty fun _ p => p.charged = true }

/-- The school charges the fee and another bears it. -/
def paidByOther : Payment := { charged := true, bearer := .other }

/-- In no situation do the two collide. -/
theorem honours_both (t : Trainee) : ¬ Collide minorBearsNothing feeIsCharged t :=
  fun ⟨_, _, h⟩ => h paidByOther ⟨fun h' => Bearer.noConfusion h', rfl⟩

theorem not_genuine : ¬ GenuineConflict minorBearsNothing feeIsCharged :=
  fun ⟨t, h⟩ => honours_both t h.1

/-! ## The reading not taken -/

/-- Framework čl. 21 st. 2 as a duty to have the trainee bear the fee. -/
def traineeMustBear : Norm Trainee Payment :=
  { feeIsCharged with deontic := .duty fun _ p => p.charged = true ∧ p.bearer = .trainee }

/-- A person aged seventeen and a half in a welding course for adults at a secondary school in Brčko. -/
def witness : Trainee := { atVocationalSchool := true, age := 17 }

theorem genuine_if_trainee_must_bear : GenuineConflict minorBearsNothing traineeMustBear :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : 17 < 18), Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => h1 h2.2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4084
