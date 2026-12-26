import BihLaw.Findings.Bih3398

/-!
# BIH-3399: leave for the care of a child after the 42nd day, a mother whether or not the father works, a father only if both parents are employed (Brčko Zakon o radu čl. 79 st. 1, 4) vs no different treatment by sex in working conditions (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2397, as a permission conflict. The result rests on three open terms.

**Settled first: čl. 79 st. 5 tač. c does not cover a mother merely because she has no job.** The father has the leave alone 'u slučaju: a) smrti majke, b) ako majka napusti dijete ili c) ako iz drugih opravdanih
razloga ne može koristiti porođajno odsustvo'. 'Drugih' ties tač. c to a and b: cases in which the mother is not there for the child. Were want of a job such a reason, every father with an unemployed wife would have the
leave under st. 5 and the opening words of st. 4, 'Ukoliko su oba roditelja u radnom odnosu', would exclude nobody. St. 7 repeats that condition for fathers with a disability. The words 'opravdani razlozi' stay open for the case
at hand (illness, for example): `otherReason` is an exception, and the theorem supposes that no such reason exists.

**St. 4 as a permission.** From its condition follows that a father whose wife has no job has no right to the leave, and the employer may refuse him. That it must refuse does not follow: čl. 19 st. 1 allows
employers' acts to give more. So this is read as in BIH-3168: the mother's leave must be granted, the father's may be refused. An employer that grants both honours both laws (`both_granted`). The pay
compensation from the District's budget (čl. 82 st. 1, 3) follows the right 'u skladu s ovim zakonom', so a father given leave by his employer's grace has none; not modelled.

**Priority.** As in BIH-3398: čl. 1 of the District's law gives way to a 'posebni zakon' only, and the general ban of the state law is not one. That sets this pair apart from BIH-3183, 3395 and 3397, where the labour law
gives way to any other law. On the other reading of čl. 1 the pair is settled (`settled_if_special_law`).

**Modelling choices.** Who acts: the employer, on the requests of a mother and a father, each employed, for a single first child under one year (for twins and later children the leave is 18 months; for adoptive parents and
guardians st. 4 has its own words). The time is after the 42nd day, up to which the leave belongs to the birth.
-/

namespace BihLaw.Findings.Bih3399

open BihLaw BihLaw.Findings.Bih3398

/-- An employed mother and an employed father of two families, who ask for leave to care for a child. -/
structure TwoParents where
  /-- days since the birth of the father's child -/
  days : Nat
  /-- the children are within the year of st. 1 -/
  withinYear : Bool
  /-- the father's wife is 'u radnom odnosu' -/
  fathersWifeEmployed : Bool
  /-- the mother of the father's child has died or has left it (st. 5 tač. a, b) -/
  motherGone : Bool
  /-- nothing but sex tells the two apart: children of one age, each with a spouse without a job, each couple agreed on the leave -/
  alikeButForSex : Bool
  deriving Repr

/-- Whose leave is granted. -/
structure Granted where
  mother : Bool
  father : Bool
  deriving Repr

/-- Čl. 79 st. 5 tač. c. `Holds`: a justified reason other than death or abandonment keeps the mother of the father's child from using the leave. -/
def otherReason : OpenTerm TwoParents :=
  { term := "iz drugih opravdanih razloga ne može koristiti porođajno odsustvo"
    source := labourSource "čl. 79 st. 5 tač. c"
    decidedBy := "the employer, or the court reviewing its decision"
    why := "the law names no reasons; that want of a job alone is none is argued from st. 4" }

/-- Čl. 79 st. 1: 'žena ima pravo na porodiljsko odsustvo u trajanju od jedne godine neprekidno'; st. 4: 'Ukoliko su oba roditelja u radnom odnosu, mogu se sporazumjeti da odsustvo …, nakon isteka četrdeset dva (42) dana od dana
rođenja djeteta, umjesto majke nastavi koristiti zaposleni otac'. Conditions: after the 42nd day, within the year, the father's wife not employed, no case of st. 5 tač. a, b. Exception: st. 5 tač. c.
Allowed: every decision that grants the mother's leave, whatever it says to the father. -/
def leaveRule : Norm TwoParents Granted :=
  { source := labourSource "čl. 79 st. 1 i 4"
    enacted := 20200101
    scope := fun s => 42 < s.days ∧ s.withinYear = true ∧ s.fathersWifeEmployed = false ∧ s.motherGone = false
    exceptions := [{ source := labourSource "čl. 79 st. 5 tač. c", holds := fun s => otherReason.Holds s }]
    deontic := .permission fun _ c => c.mother = true }

/-- ZZD čl. 2 st. 1 ('spola'), čl. 2 st. 2, čl. 6 tač. a ('rada i radnih uslova'). Two employees alike but for their sex are treated alike. Exceptions: čl. 5, both sentences; the second reaches
tač. a (women, temporary measures) and tač. g (family relations, protection of children). -/
def equalTreatment : Norm TwoParents Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.alikeButForSex = true
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoParents).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoParents).Holds s }]
    deontic := .duty fun _ c => c.mother = c.father }

/-- Children of three months. -/
def witness : TwoParents := { days := 90, withinYear := true, fathersWifeEmployed := false, motherGone := false, alikeButForSex := true }

/-- The witness in words: an employer has a mother and a father of children of three months; her husband and his wife have no job, both wives are well, and each couple agrees that the employee stays with the child. The employer
grants her leave, as it must, and refuses his, as čl. 79 st. 4 lets it. The state law forbids that difference, unless a court finds it justified or proportionate under čl. 5. -/
theorem conflict (h0 : ¬ otherReason.Holds witness) (h1 : ¬ (justified TwoParents).Holds witness) (h2 : ¬ (proportionate TwoParents).Holds witness) :
    GenuineConflict leaveRule equalTreatment := by
  refine ⟨witness, ⟨⟨⟨by decide, rfl, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ⟨true, false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases List.mem_singleton.mp he
    exact h0 hh
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh

/-! ## Controls -/

/-- If st. 5 tač. c covers the case, the father has the right and nothing collides. -/
theorem no_collision_if_otherReason (s : TwoParents) (h : otherReason.Holds s) : ¬ Collide leaveRule equalTreatment s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoParents) (h : (justified TwoParents).Holds s) : ¬ Collide leaveRule equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- An employer that grants both requests honours both laws. -/
theorem both_granted (s : TwoParents) :
    (∃ p, leaveRule.deontic = .permission p ∧ p s ⟨true, true⟩) ∧ ∃ f, equalTreatment.deontic = .duty f ∧ f s ⟨true, true⟩ :=
  ⟨⟨_, rfl, rfl⟩, _, rfl, rfl⟩

/-- The reading of čl. 1 not taken: were the state law a 'posebni zakon', the pair would be settled for it. -/
theorem settled_if_special_law :
    Settled equalTreatment { leaveRule with yields := fun src => src.act = "Zakon o zabrani diskriminacije" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih3399
