import BihLaw.Defeasible

/-!
# BIH-4482, cross-check (MH-3975)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Canton (Županija Zapadnohercegovačka), law on supplementary rights: a 'branitelj' is a member of the Croatian Defence Council
(HVO), of the police or of the HOS (čl. 3 tač. a, 'u daljem tekstu: Oružane snage'); a 'razvojačeni branitelj' is a member of
those Oružane snage for at least a year (čl. 9 st. 1). The rights belong to the classes of čl. 1. The Army of the Republic of
BiH is not named anywhere in the law.

Federation, law on the rights of defenders, čl. 2 st. 1: defenders are the members of the Army of the Republic of BiH, of the
HVO and of the police. St. 5: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u
svim oblastima i nivoima vlasti koje se tiču branilaca i članova njihovih porodica.' The canton is one of the levels of
government, and its law regulates rights of defenders.

Corrected after the comparison with the first module: `byRulemaker` tells general rules from a decision on one request, since
'kod regulisanja' may bind only who makes rules. The first version took both together. The witness is now a case of rules, so
`conflict` and `conflict_if_only_rulemakers_bound` hold on both readings.
-/

namespace BihLaw.Findings.Bih4482CrossCheck

/-- Someone who asks for a supplementary right as a demobilised defender. -/
structure Applicant where
  /-- The treatment is laid down in general rules on the right, by the ministry or a municipality (canton čl. 16 st. 3, 26, 31
  st. 3); `false`: a body decides on one request. -/
  byRulemaker : Bool
  /-- 'pripadnik Armije Republike Bosne i Hercegovine'. -/
  inArmyOfRBiH : Bool
  /-- 'pripadnik Hrvatskog vijeća odbrane'. -/
  inHVO : Bool
  /-- 'i policije nadležnog tijela unutarnjih poslova'. -/
  inPolice : Bool
  /-- 'pripadnik hrvatskih obrambenih snaga (HOS-a)'. -/
  inHOS : Bool
  /-- Took part in the preparation and the defence before 18. 9. 1991, engaged by the competent bodies (canton čl. 3 tač. a,
  second limb). -/
  engagedBefore18Sep1991 : Bool
  /-- Took part in the defence of BiH between 18. 9. 1991 and the end of the period of both laws. -/
  tookPartInDefence : Bool
  /-- 'razvojačen rješenjem nadležnog vojnog … tijela'; 'demobilizirani rješenjem nadležnog vojnog organa'. -/
  demobilisedByDecision : Bool
  /-- Full months of service in the period (canton čl. 9 st. 1: 'minimalno godinu dana'). -/
  monthsServed : Nat
  /-- 'prebivalište na području Županije Zapadnohercegovačke' (canton čl. 1). -/
  residesInCanton : Bool
  /-- Belongs to another class of canton čl. 1: disabled veteran, holder of an honour of čl. 8, or family member. -/
  inAnotherClass : Bool
  /-- Can obtain the right on another basis (canton čl. 49 st. 1). -/
  hasOtherBasis : Bool
  /-- Left the unit without leave, or injured himself to avoid service (canton čl. 50; federal čl. 36 st. 1 tač. 1, 2), or was
  convicted of an offence of federal čl. 36 st. 1 tač. 3. -/
  barred : Bool
  /-- The own conditions of the right asked for are met (for the aid of canton čl. 16: costs of treatment that health insurance
  does not cover). -/
  meetsConditionsOfRight : Bool

/-- How the rules on the canton's supplementary rights, and the body that applies them, treat the applicant. -/
structure Treatment where
  /-- Counts as a defender for the canton's supplementary rights. -/
  defenderForCanton : Bool
  /-- The supplementary right is recognised. -/
  rightRecognised : Bool
  /-- Counts as a defender for the rights of the federal law itself. Used only in a control. -/
  defenderForFederalLaw : Bool
  deriving DecidableEq

def cantonLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
  gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22"
  article := article

def defendersLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o pravima branilaca i članova njihovih porodica"
  gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26"
  article := article

/-- Canton čl. 3 tač. a, whoever it covers: 'pripadnik Hrvatskog vijeća odbrane i policije … te pripadnik hrvatskih obrambenih
snaga (HOS-a) … kao i osoba koja je sudjelovala u pripremi za obranu i u obrani … prije 18.09.1991.godine'. -/
def cantonalForces (p : Applicant) : Prop :=
  p.inHVO = true ∨ p.inPolice = true ∨ p.inHOS = true ∨ p.engagedBefore18Sep1991 = true

/-- Canton čl. 1, 3 tač. a, 9 st. 1: with residence in the canton, but outside the forces the law names and outside every other
class of čl. 1, the applicant is no defender and no demobilised defender, and has none of the rights. The rights exist only by
this law, so whoever is in no class of it is refused; čl. 26 binds the municipalities, which regulate the rights of čl. 25, to
the same classes. -/
def canton : Norm Applicant Treatment where
  source := cantonLaw "čl. 3 tač. a; čl. 9 st. 1; čl. 26"
  enacted := 20200222
  scope := fun p => p.residesInCanton = true ∧ ¬ cantonalForces p ∧ p.inAnotherClass = false
  deontic := .duty fun _ c => c.defenderForCanton = false ∧ c.rightRecognised = false

/-- Federal čl. 2 st. 1: 'pripadnici Armije Republike Bosne i Hercegovine, Hrvatskog vijeća obrane i policije … koji su
učestvovali u odbrani … i koji su demobilizirani rješenjem nadležnog vojnog organa'; čl. 36 st. 1 (who can have no rights).
St. 5: this definition is used and applied in regulating the rights of defenders at every level of government. Granted to the
canton: residence, its year of service, 'po drugom osnovu', and the conditions of the single right; st. 5 settles only who is a
defender. -/
def federation : Norm Applicant Treatment where
  source := defendersLaw "čl. 2 st. 1, 5"
  scope := fun p => (p.inArmyOfRBiH = true ∨ p.inHVO = true ∨ p.inPolice = true) ∧ p.tookPartInDefence = true ∧
    p.demobilisedByDecision = true ∧ 12 ≤ p.monthsServed ∧ p.residesInCanton = true ∧ p.hasOtherBasis = false ∧
    p.barred = false ∧ p.meetsConditionsOfRight = true
  deontic := .duty fun _ c => c.defenderForCanton = true

/-- A man living in Ljubuški served in the Army of the Republic of BiH for three years, from 1992, and was demobilised by the
decision of its competent body. He was never in the HVO, the police or the HOS, is no disabled veteran, holds no honour and is
in no family of the law. The ministry lays down in its rulebook who can ask for the aid for treatment; his costs are not covered
by health insurance. -/
def witness : Applicant where
  byRulemaker := true
  inArmyOfRBiH := true
  inHVO := false
  inPolice := false
  inHOS := false
  engagedBefore18Sep1991 := false
  tookPartInDefence := true
  demobilisedByDecision := true
  monthsServed := 36
  residesInCanton := true
  inAnotherClass := false
  hasOtherBasis := false
  barred := false
  meetsConditionsOfRight := true

theorem canton_applies : canton.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [canton, witness, cantonalForces])

theorem federation_applies : federation.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [federation, witness])

/-- The applicant of `witness` is no defender under the canton's own definition and a defender under the federal one, which the
canton must use when it regulates defenders' rights. The laws are of two legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨witness, ⟨canton_applies, federation_applies, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.1.symm.trans h2)

/-- St. 5 read narrowly: it binds only whoever makes the rules. -/
def federationForRulemakers : Norm Applicant Treatment :=
  { federation with scope := fun p => federation.scope p ∧ p.byRulemaker = true }

/-- The same witness collides on the narrow reading. -/
theorem conflict_if_only_rulemakers_bound : GenuineConflict canton federationForRulemakers := by
  refine ⟨witness, ⟨canton_applies, Norm.applies_of_no_exceptions rfl ⟨federation_applies.1, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.1.symm.trans h2)

/-- Control: on the narrow reading nothing collides for a body that only decides on a request. -/
theorem no_collision_for_deciding_body {p : Applicant} (h : p.byRulemaker = false) :
    ¬ Collide canton federationForRulemakers p :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- Control: a member of the HVO, the police or the HOS, also one who served in the Army as well, meets no refusal. -/
theorem no_collision_for_cantonal_forces {p : Applicant} (h : cantonalForces p) : ¬ Collide canton federation p :=
  fun hc => hc.1.1.2.1 h

/-- Control: so too a disabled veteran, a holder of an honour of čl. 8 or a family member, by that class. -/
theorem no_collision_in_another_class {p : Applicant} (h : p.inAnotherClass = true) : ¬ Collide canton federation p :=
  fun hc => Bool.noConfusion (hc.1.1.2.2.symm.trans h)

/-- The reading not taken: the federal definition serves only the federal law ('u smislu ovog zakona', st. 1), and the canton
chooses whom it gives rights of its own. That is st. 1 without st. 5. -/
def federationForItsOwnLaw : Norm Applicant Treatment :=
  { federation with deontic := .duty fun _ c => c.defenderForFederalLaw = true }

theorem no_collision_without_st5 (p : Applicant) : ¬ Collide canton federationForItsOwnLaw p :=
  fun h => h.2.2 ⟨false, false, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih4482CrossCheck
