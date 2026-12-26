import BihLaw.Defeasible

/-!
# BIH-1568, cross-check (MH-1773)

Second formalization, written without reading `BihLaw.Findings.Bih1568` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1773 and the text in `corpus/`.

**The canton's constitution.** Ustav Županije Zapadnohercegovačke čl. 79a (Amendment XXIII, 17/00): "Kada se aktima
institucija Bosne i Hercegovine ili aktima Federacije, protivno Ustavu Županije, Ustavu Federacije i Ustavu Bosne i
Hercegovine narušava ravnopravnost Županije, ili se na drugi način ugrožavaju njezina prava i zakoniti interesi, a pri tome
nije osigurana njihova zaštita, tijela Županije, privremeno do odluke Ustavnog suda Federacije odnosno Ustavnog suda Bosne i
Hercegovine, a u slučajevima kada mogu nastupiti neotklonjive štetne posljedice, donose akte i poduzimaju mjere radi zaštite
prava i interesa Županije."

**The BiH Constitution.** Čl. III st. 3 tač. b: "Entiteti i sve njihove administrativne jedinice će se u potpunosti
pridržavati ovog Ustava, kojim se stavljaju van snage zakonske odredbe Bosne i Hercegovine i ustavne i zkonske odredbe
entiteta koje mu nisu saglasne, kao i odluka institucija Bosne i Hercegovine." Compliance is owed to the Constitution "kao i
odluka institucija"; the canton is an administrative unit of the Federation. The sentence has no exception for a decision
the canton holds unconstitutional. Whether one is, the Constitutional Court decides (čl. VI st. 3), finally (čl. VI st. 4).

**Two readings the result rests on.**
* Čl. 79a does not say in words that a protective act may depart from the act it answers. It is read so because it gives
  the canton's bodies measures *against the effects* of that act, only *until* the court decides and only where the harm could
  not be undone: a measure that left the act fully carried out would not prevent that harm. Measures that comply (a request
  to the court, a protest) are allowed too and clash with nothing (`compliant_measure_no_clash`).
* A decision said to be contrary to the BiH Constitution binds until the court sets it aside. Otherwise each unit would
  judge for itself which decisions bind it, against "u potpunosti" and čl. VI. The conflict does not need this reading where
  the canton's interests are threatened "na drugi način" (the second case, for which the article does not clearly ask that
  the act be unconstitutional).

Čl. 58 st. 3 of the canton's constitution binds municipal statutes to the BiH Constitution; it has no clause giving čl. 79a
way to that Constitution, nor is there one in čl. 79a.

**After the comparison** (added once the blind module was committed; no definition or theorem changed). The first module makes the
first reading above an open term and proves the conflict only if it holds; this one assumes it in `protectiveMeasures`. The first
is right that the text does not settle it: čl. 79a names the aim of the measures and no power to depart from the act. On the
narrow reading nothing collides (`Bih1568.no_conflict_narrow`), so `conflict` here holds on the wide reading only, and the
finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1568CrossCheck

open BihLaw

/-- Whose act affects the canton: "aktima institucija Bosne i Hercegovine ili aktima Federacije". -/
inductive Issuer where
  | institutionOfBiH
  | federation
  deriving DecidableEq, Repr

/-- A body of the canton faced with an act of a higher level of government. -/
structure Situation where
  issuer : Issuer
  /-- the act is a decision ("odluka") that binds the canton, not an opinion or a recommendation -/
  bindingDecision : Bool
  /-- the competent constitutional court has decided on the act -/
  courtDecided : Bool
  /-- the court has set the act aside -/
  setAside : Bool
  deriving DecidableEq, Repr

/-- An act or measure of the canton's body. -/
structure Measure where
  /-- "radi zaštite prava i interesa Županije" -/
  protective : Bool
  /-- "privremeno do odluke Ustavnog suda": it lasts only until the court decides -/
  temporary : Bool
  /-- under the measure the canton still complies fully with the act of the higher level -/
  complies : Bool
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution
    act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article := "čl. 79a" }

def bihSrc : Source :=
  { jurisdiction := .state, rank := .constitution
    act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. III st. 3 tač. b" }

/-! ### Open terms of čl. 79a -/

def equalityInfringed : OpenTerm Situation where
  term := "protivno Ustavu Županije, Ustavu Federacije i Ustavu Bosne i Hercegovine narušava ravnopravnost Županije"
  source := cantonSrc
  decidedBy := "the bodies of the canton provisionally, then the constitutional court"
  why := "whether an act infringes the canton's equality contrary to three constitutions is a judgment of constitutionality"

def interestsThreatened : OpenTerm Situation where
  term := "na drugi način ugrožavaju njezina prava i zakoniti interesi"
  source := cantonSrc
  decidedBy := "the bodies of the canton provisionally, then the constitutional court"
  why := "the article does not say which interests are lawful or when they are threatened"

def notProtected : OpenTerm Situation where
  term := "nije osigurana njihova zaštita"
  source := cantonSrc
  decidedBy := "the bodies of the canton provisionally, then the constitutional court"
  why := "the article does not say which protection is enough"

def irreparable : OpenTerm Situation where
  term := "mogu nastupiti neotklonjive štetne posljedice"
  source := cantonSrc
  decidedBy := "the bodies of the canton provisionally, then the constitutional court"
  why := "a forecast of harm and of whether it could be undone"

/-- Čl. 79a: an act of the institutions of BiH or of the Federation (every `Issuer`); it infringes the canton's equality or
otherwise threatens its rights and lawful interests; their protection is not secured; harm that cannot be undone may follow;
the court has not decided. The canton's bodies may then take a temporary measure to protect the canton. The date Amendment
XXIII (signed 9. 11. 2000) entered into force is not in the corpus, so `enacted` is left out; no rule here uses it. -/
def protectiveMeasures : Norm Situation Measure where
  source := cantonSrc
  scope s := (equalityInfringed.Holds s ∨ interestsThreatened.Holds s) ∧ notProtected.Holds s ∧
    irreparable.Holds s ∧ s.courtDecided = false
  deontic := .permission fun _ m => m.protective = true ∧ m.temporary = true

/-- Čl. III st. 3 tač. b: the canton (an administrative unit of an entity) complies fully with the decisions of the
institutions of BiH, as long as the Constitutional Court has not set them aside. In force from 14. 12. 1995 (čl. XII). -/
def fullCompliance : Norm Situation Measure where
  source := bihSrc
  enacted := 19951214
  scope s := s.issuer = .institutionOfBiH ∧ s.bindingDecision = true ∧ s.setAside = false
  deontic := .duty fun _ m => m.complies = true

/-- A binding decision of an institution of BiH on which the Constitutional Court has not yet decided. -/
def witness : Situation := ⟨.institutionOfBiH, true, false, false⟩

/-- The canton's body suspends the decision in the canton until the court decides. -/
def suspension : Measure := ⟨true, true, false⟩

/-- An institution of BiH issues a binding decision; the canton's bodies find that it infringes the canton's equality or
threatens its interests, that these are not protected and that the harm could not be undone; the court has not decided. Čl.
79a then allows them to suspend the decision in the canton for the time being, and čl. III st. 3 tač. b requires full
compliance with it. The norms are of two legal orders and neither gives way. -/
theorem conflict (h : equalityInfringed.Holds witness ∨ interestsThreatened.Holds witness)
    (hd : Determined [notProtected, irreparable] witness) :
    GenuineConflict protectiveMeasures fullCompliance :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h, hd _ (by simp), hd _ (by simp), rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      suspension, ⟨rfl, rfl⟩, fun hc => by cases hc⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The BiH Constitution is the one to apply wherever both govern (*lex superior*, which does not reconcile). -/
theorem prevails {s : Situation} (hp : protectiveMeasures.applies s) (hf : fullCompliance.applies s) :
    Prevails fullCompliance protectiveMeasures s := by
  refine ⟨hf, hp, ⟨.superior, Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inr ⟨_, rfl⟩)⟩), fun h => h⟩, ?_⟩
  intro β hb
  cases β with
  | specialis => exact Jurisdiction.noConfusion (hb.1 : Jurisdiction.canton _ = .state)
  | posterior => exact Jurisdiction.noConfusion (hb.1 : Jurisdiction.canton _ = .state)
  | superior =>
    rcases hb.1 with ⟨hj, _⟩ | ⟨hj, _⟩ | h
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.canton _ = .state)
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.canton _ = .state)
    · exact h
  | express => rcases hb with h | ⟨h, _⟩ <;> exact h

/-- A protective measure under which the canton still complies is allowed by one norm and lawful under the other: the
conflict lies only in measures that depart from the decision. -/
theorem compliant_measure_no_clash :
    ∃ m : Measure, (m.protective = true ∧ m.temporary = true) ∧ m.complies = true :=
  ⟨⟨true, true, true⟩, ⟨rfl, rfl⟩, rfl⟩

/-- Against an act of the Federation čl. III st. 3 tač. b is silent, so this pair does not collide there. -/
theorem no_collision_federation {s : Situation} (h : s.issuer = .federation) :
    ¬ Collide protectiveMeasures fullCompliance s := by
  intro hc
  have := hc.2.1.1.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1568CrossCheck
