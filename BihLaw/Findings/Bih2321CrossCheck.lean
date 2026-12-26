import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2321, cross-check (MH-2153)

Second formalization, written without reading `BihLaw.Findings.Bih2321` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2153 and the whole text of the Zakon o državljanstvu Bosne i
Hercegovine (official consolidated text, Službeni glasnik BiH 22/16) in `corpus/`.

Čl. 9 st. 1: "Stranac koji je podnio zahtjev za sticanje državljanstva BiH može steći državljanstvo naturalizacijom ako
ispunjava slijedeće uslove: a) … k) … i l) …" The points are joined ('ispunjava slijedeće uslove', 'k) … i l)'): all are
needed. Point d): "da mu nije izrečena mjera sigurnosti protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja
stranaca sa teritorije Bosne i Hercegovine od strane organa čiji je legalitet uspostavljen Ustavom i da je ova odluka još
uvijek na snazi".

**Reading of d).** Two clauses, each opening with 'da' and joined by 'i', both governed by 'ispunjava slijedeće uslove':

1. no such measure was imposed. 'ili' stands under the negation: neither the one measure nor the other;
2. 'ova odluka' is still in force. The only decision the point mentions is the one that imposes such a measure, by such a
   body; 'ova' can point to nothing else, and čl. 9 mentions no other decision.

The situation lists the measures imposed on the applicant, each with its kind, the body and whether it is in force. That a
decision in force was made is not assumed as an axiom: it is what being on the list means.

**What the point was surely meant to say**: no such measure that is still in force. On that reading the rule is live
(`live_as_intended`), so the defect is one of the wording alone. The state evidence rulebook (pravilnik o preciziranju
dokaza, čl. 2) asks only for proof that no measure was imposed and drops the second clause.

**Reach.** Čl. 12, 13, 14 and 15 free their applicants from other points of čl. 9 st. 1 and never from d).
-/

namespace BihLaw.Findings.Bih2321CrossCheck

open BihLaw

inductive MeasureKind where
  /-- 'mjera sigurnosti protjerivanja stranaca iz zemlje' -/
  | protjerivanje
  /-- 'zaštitna mjera udaljivanja stranaca sa teritorije Bosne i Hercegovine' -/
  | udaljenje
  /-- any other measure -/
  | druga
  deriving DecidableEq, Repr

/-- A decision that imposed a measure on the applicant. -/
structure Measure where
  kind : MeasureKind
  /-- by a body 'čiji je legalitet uspostavljen Ustavom' -/
  constitutionalBody : Bool
  /-- the decision is still in force -/
  inForce : Bool
  deriving DecidableEq, Repr

/-- An applicant for naturalisation. -/
structure Applicant where
  foreigner : Bool
  applied : Bool
  age : Nat
  /-- full years of approved permanent residence before the application (b) -/
  permanentResidenceYears : Nat
  /-- the decisions that imposed a measure on the applicant (d) -/
  measures : List Measure
  /-- the longest prison sentence for an intentional offence in the eight years of point e), in months -/
  longestSentenceMonths : Nat
  /-- the former citizenship was renounced or otherwise lost (f) -/
  formerCitizenshipLost : Bool
  /-- a bilateral agreement provides otherwise (f) -/
  treatyOtherwise : Bool
  /-- renunciation or loss is not allowed (f) -/
  lossNotAllowed : Bool
  /-- criminal proceedings are pending against the applicant (g) -/
  proceedingsPending : Bool
  /-- all tax and other financial obligations are settled (j) -/
  obligationsSettled : Bool
  /-- the declaration of point k) is signed -/
  declarationSigned : Bool
  /-- a valid guarantee of acquiring citizenship of BiH (l) -/
  guarantee : Bool

/-- Whether citizenship is granted. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- The conditions of čl. 9 that the deciding authority has to judge, as any predicates whatever: the theorem holds for
every way of determining them, so the finding rests on none. (Changed after the comparison: the module as first committed,
before the first module was opened, wrote them as six `OpenTerm`s; statement and proof of `defect` are otherwise the same.) -/
structure Judged where
  /-- c) 'dovoljno poznaje pismo i jezik' -/
  jezik : Applicant → Prop
  /-- f) giving up the former citizenship 'se ne može razumno zahtijevati' -/
  odricanjeNerazumno : Applicant → Prop
  /-- g) the proof 'ne može razumno zahtijevati' -/
  dokazNerazuman : Applicant → Prop
  /-- h) 'ne predstavlja prijetnju po sigurnost Bosne i Hercegovine' -/
  nijePrijetnja : Applicant → Prop
  /-- i) 'stalni izvor prihoda u iznosu koji omogućava egzistenciju' or 'pouzdan dokaz o finansijskim izvorima' -/
  prihodi : Applicant → Prop
  /-- st. 2: 'osnovani razlozi za sumnju' of a danger to security and public order, or 'nije u skladu sa interesima' -/
  protivInteresa : Applicant → Prop

/-- The measures of point d): expulsion or removal, by a body whose legality the Constitution establishes. -/
def Measure.OfPointD (m : Measure) : Prop :=
  (m.kind = .protjerivanje ∨ m.kind = .udaljenje) ∧ m.constitutionalBody = true

/-- First clause of d): 'da mu nije izrečena mjera … ili zaštitna mjera …'. -/
def noneImposed (s : Applicant) : Prop := ∀ m ∈ s.measures, ¬ m.OfPointD

/-- Second clause of d): 'da je ova odluka još uvijek na snazi', the decision that imposed such a measure. -/
def decisionInForce (s : Applicant) : Prop := ∃ m ∈ s.measures, m.OfPointD ∧ m.inForce = true

/-- Point d) as written: both clauses. -/
def pointD (s : Applicant) : Prop := noneImposed s ∧ decisionInForce s

/-- Point d) as surely meant: no such measure that is still in force. -/
def pointDIntended (s : Applicant) : Prop := ∀ m ∈ s.measures, m.OfPointD → m.inForce = false

/-- The conditions of čl. 9 st. 1 other than d). -/
def otherConditions (j : Judged) (s : Applicant) : Prop :=
  s.foreigner = true ∧ s.applied = true ∧
  18 ≤ s.age ∧
  3 ≤ s.permanentResidenceYears ∧
  j.jezik s ∧
  s.longestSentenceMonths ≤ 36 ∧
  (s.formerCitizenshipLost = true ∨ s.treatyOtherwise = true ∨ s.lossNotAllowed = true ∨ j.odricanjeNerazumno s) ∧
  (s.proceedingsPending = false ∨ j.dokazNerazuman s) ∧
  j.nijePrijetnja s ∧
  j.prihodi s ∧
  s.obligationsSettled = true ∧
  s.declarationSigned = true ∧
  s.guarantee = true

/-- Čl. 9 st. 1 with point d) read as `d`: a foreigner who applied and meets all the points may be naturalised. St. 2
(security, public order, interests of BiH) is an exception. -/
def naturalisationWith (j : Judged) (d : Applicant → Prop) : Norm Applicant Outcome where
  source := src "čl. 9 st. 1"
  scope s := otherConditions j s ∧ d s
  exceptions := [⟨src "čl. 9 st. 2", j.protivInteresa⟩]
  deontic := .permission fun _ o => o = .granted

/-- Čl. 9 st. 1 as written. -/
def naturalisation (j : Judged) : Norm Applicant Outcome := naturalisationWith j pointD

/-- No applicant meets point d): the decision that must still be in force is one the first clause says was never made. -/
theorem pointD_unmeetable (s : Applicant) : ¬ pointD s :=
  fun ⟨hnone, m, hm, hd, _⟩ => hnone m hm hd

/-- As written, the conditions of čl. 9 st. 1 can never hold together. What the authority judges in the other points plays no part. -/
theorem defect (j : Judged) : DeadRule (naturalisation j) :=
  deadRule_of_formal (P := pointD) (fun _ h => h.2) pointD_unmeetable

/-- An applicant on whom no measure was ever imposed and who meets every other formal condition. -/
def ordinary : Applicant := ⟨true, true, 30, 5, [], 0, true, false, false, false, true, true, true⟩

/-- Control: read as surely meant, the rule is live for the ordinary applicant, once the authority finds the open
conditions met. So nothing but the second clause of d) kills it. -/
theorem live_as_intended (j : Judged) (hc : j.jezik ordinary) (hh : j.nijePrijetnja ordinary) (hi : j.prihodi ordinary) :
    ¬ DeadRule (naturalisationWith j pointDIntended) :=
  not_deadRule_of_scope (s := ordinary)
    ⟨⟨rfl, rfl, by decide, by decide, hc, by decide, Or.inl rfl, Or.inl rfl, hh, hi,
      rfl, rfl, rfl⟩, fun _ hm => by cases hm⟩

/-- Control: the first clause alone (what the evidence rulebook asks for) is met by the ordinary applicant. -/
theorem first_clause_meetable : noneImposed ordinary := fun _ hm => by cases hm

end BihLaw.Findings.Bih2321CrossCheck
