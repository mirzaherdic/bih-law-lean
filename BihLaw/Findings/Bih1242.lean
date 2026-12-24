import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1242 (rejected): who adopts the 'predškola' programme in Kanton 10: the preschool institution with the Ministry's consent, as every kind of programme (Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 31 st. 2) vs the Ministry (čl. 63 st. 4)

Formalized in MH-963. Narodne novine Hercegbosanske županije 8/09; paragraphs counted by position.

* čl. 31 st. 2: 'Sve vrste programa odgoja i obrazovanja predškolske djece donosi predškolska ustanova uz suglasnost
  Ministarstva uključujući i programe za: a) djecu s teškoćama … b) nadarenu djecu … c) rano učenje stranih jezika … d) djecu
  pripadnike etničkih manjina …'
* čl. 63 st. 4: 'Sredstva iz proračuna Županije doznačivat će se kao dotacije predškolskim ustanovama za realizaciju programa
  "predškole" kojeg donosi Ministarstvo.'
* čl. 23: 'U predškolskim ustanovama u Županiji upotrebljavaju se sljedeći programi: a) cjeloviti razvojni programi, …
  f) programi za djecu prije polaska u osnovnu školu … (program "predškole"), g) dopunski programi.'
* čl. 8: 'Predškolske ustanove obavljaju djelatnost … sukladno planovima i programima čije zajedničke osnove propisuje
  Ministarstvo, a izvedbene programe u cijelosti izraduju predškolske ustanove.'

**Why there is no genuine conflict.** Either the two provisions speak of one document or of two.
* One document (`Reading.oneDocument`): čl. 31 st. 2 is the rule for all kinds of programme, čl. 63 st. 4 names the adopting
  body of one of the kinds čl. 23 lists. It is the strictly narrower norm of the same act, no clause orders the two, and *lex
  specialis* settles them for the Ministry (`settled`).
* Two documents (`Reading.twoDocuments`, čl. 8): the Ministry adopts the programme's foundation and the institution the
  programme it implements. Nothing collides (`no_collision_two_documents`).

Situation: a programme used in a preschool institution, for both norms alike: čl. 63 st. 4 speaks of grants 'predškolskim
ustanovama', čl. 31 st. 2 of what the institution adopts. A 'predškola' at a primary school (čl. 29 st. 2) has no preschool
institution that could adopt it and is outside both.
-/

namespace BihLaw.Findings.Bih1242

/-- The kinds of programme used in preschool institutions (čl. 23). -/
inductive Kind where
  | integral
  | specialised
  | individual
  | intervention
  | parental
  | predskola
  | supplementary
  deriving Repr, DecidableEq

/-- The two levels of čl. 8. -/
inductive Level where
  | foundation
  | implementing
  deriving Repr, DecidableEq

/-- A programme document of a preschool institution, to be adopted. -/
structure Programme where
  kind : Kind
  level : Level
  deriving Repr

inductive Adopter where
  | institution
  | ministry
  deriving Repr, DecidableEq

/-- Whether 'program' means the same document in both provisions, or the two levels of čl. 8. -/
inductive Reading where
  | oneDocument
  | twoDocuments
  deriving Repr, DecidableEq

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 8/09",
    article := article }

/-- čl. 31 st. 2 (quoted above). Conditions: a programme of any kind; on the second reading, the implementing programme.
Compliant: the institution adopts it (with the Ministry's consent, which is not adoption). -/
def institutionAdopts (r : Reading) : Norm Programme Adopter :=
  { source := k10 "čl. 31 st. 2"
    scope := fun p => r = .twoDocuments → p.level = .implementing
    deontic := .duty fun _ a => a = .institution }

/-- čl. 63 st. 4 (quoted above). Conditions: the 'predškola' programme; on the second reading, its foundation. Compliant: the
Ministry adopts it. -/
def ministryAdopts (r : Reading) : Norm Programme Adopter :=
  { source := k10 "čl. 63 st. 4"
    scope := fun p => p.kind = .predskola ∧ (r = .twoDocuments → p.level = .foundation)
    deontic := .duty fun _ a => a = .ministry }

/-- On the first reading the two do collide, over the 'predškola' of a kindergarten in Tomislavgrad. -/
theorem collide_one_document (l : Level) :
    Collide (ministryAdopts .oneDocument) (institutionAdopts .oneDocument) { kind := .predskola, level := l } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reading.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h), ?_⟩
  intro a ⟨h1, h2⟩
  exact Adopter.noConfusion (h1.symm.trans h2)

/-- The 'predškola' is one of the kinds, so čl. 63 st. 4 is strictly narrower and prevails as *lex specialis*. -/
theorem settled : Settled (ministryAdopts .oneDocument) (institutionAdopts .oneDocument) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ h => Reading.noConfusion h,
      ⟨{ kind := .integral, level := .implementing }, fun h => Reading.noConfusion h, fun h => Kind.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the second reading the provisions speak of different documents. -/
theorem no_collision_two_documents (p : Programme) :
    ¬ Collide (ministryAdopts .twoDocuments) (institutionAdopts .twoDocuments) p := by
  intro ⟨ha, hb, _⟩
  exact Level.noConfusion ((ha.1.2 rfl).symm.trans (hb.1 rfl))

/-- On either reading there is no genuine conflict. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (ministryAdopts r) (institutionAdopts r) := by
  intro ⟨p, h⟩
  cases r with
  | oneDocument => exact not_genuine_of_settled (Or.inl settled) h
  | twoDocuments => exact no_collision_two_documents p h.1

end BihLaw.Findings.Bih1242
