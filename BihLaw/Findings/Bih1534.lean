import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1534 (rejected): arbitral decision without reasons where the parties agreed so (K10 čl. 155 st. 2) vs reasons in every decision (ZM čl. 20 st. 5 tač. c)

Formalized in MH-1061. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o mirnom rješavanju
radnih sporova (Službene novine Federacije BiH 49/21; "ZM").

* K10 čl. 154: 'Strane u sporu mogu rješavanje kolektivnog radnog spora sporazumno povjeriti arbitraži.' (st. 1) 'Imenovanje arbitara i
  arbitražnog vijeća i druga pitanja u svezi s arbitražnim postupkom uređuju se kolektivnim ugovorom ili sporazumom strana.' (st. 2)
* K10 čl. 155 st. 2: 'Arbitražna odluka mora biti obrazložena, osim ako strane u sporu ne odluče drukčije.'
* ZM čl. 20 st. 5: 'Odluka iz stava (1) ovog člana sadrži: … c) obrazloženje, …'
* ZM čl. 18 st. 2 and 3: the council has one arbitrator chosen by each side and a third named by the federal minister, who forms it.
* ZM čl. 18 st. 10: 'Formiranje arbitražnog vijeća za područje kantona, njegov sastav, način rada i druga pitanja koja se odnose na rad tog vijeća
  uređuju se propisom kantona.' Čl. 33: until that regulation, on those questions 'primjenjuju se odredbe ovog zakona'.

**Rejected: the federal law gives way itself.** The candidate rested on reading čl. 18 st. 10 as covering the council but not its decision.
That reading is not taken:
* The council exists to decide: it is formed 'radi konačnog rješavanja radnog spora' (čl. 2 tač. h), and an arbitrator 'donosi odluku' (tač. d).
  What its decision must contain is a question 'koja se odnosi na rad tog vijeća'. Čl. 18 st. 7 counts even the 'postupak odlučivanja' among the
  questions 'vezana uz njegov rad'.
* For the federal council's own rules st. 7 adds 'ako ovim zakonom nije drugačije određeno'. St. 10 has no such reservation for the canton's.
* Čl. 33 applies the federal provisions to these questions only 'do donošenja' of the cantonal regulation.
* K10 čl. 154 and 155, later than ZM, are a cantonal regulation on exactly this. They speak of an arbitration whose members the parties
  name by agreement. Under ZM only a canton's council may be formed otherwise than by čl. 18 st. 2 and 3, and only by force of st. 10. So an arbitration
  of K10 čl. 154 is a canton's council, governed by the cantonal regulation, or it is no council of ZM at all; čl. 20 st. 5 stands against
  the cantonal rule in neither case. A council the federal minister forms is not an arbitration of K10 čl. 154 (`no_collision_federal_council`).
So the federal norm `yields` to the cantonal one, an express clause that settles the pair (`settled`, `not_genuine`). The control
`genuine_if_not_yielding` shows that the rejection rests on this reading: without it the pair collides.

**The common questions do not matter here.** If ZM ended the cantonal articles (K10 čl. 171 st. 1, not read so: ZM is older, and the clause speaks
of a later adoption), or were a 'drugi zakon' in čl. 1 of K10 (left open, an `OpenTerm`), the cantonal norm would not apply, and nothing
would collide either.

Modelling choice. Conduct: whether the decision gives reasons. Situation: one collective dispute given to arbitration.
-/

namespace BihLaw.Findings.Bih1534

/-- Who formed the arbitration council. -/
inductive Council where
  /-- Named by the parties' agreement for a dispute in the canton (K10 čl. 154 st. 2; ZM čl. 18 st. 10). -/
  | cantonal
  /-- Formed by the federal minister (ZM čl. 18 st. 2 and 3). -/
  | federal
  deriving Repr, DecidableEq

/-- An arbitration in Kanton 10. -/
structure Case where
  council : Council
  /-- 'kolektivni radni spor' (K10 čl. 150 st. 1, 154 st. 1; ZM čl. 2 tač. f) -/
  collectiveDispute : Bool
  /-- The parties entrusted the dispute to arbitration by agreement (K10 čl. 154 st. 1; ZM čl. 18 st. 1). -/
  entrustedByAgreement : Bool
  /-- 'osim ako strane u sporu ne odluče drukčije' (K10 čl. 155 st. 2) -/
  partiesWaivedReasons : Bool
  /-- A special regulation on peaceful settlement was adopted after the cantonal law (K10 čl. 171 st. 1). -/
  laterSpecialRegulation : Bool
  /-- A special law regulates the matter otherwise (ZM čl. 1 st. 1). -/
  specialLaw : Bool
  deriving Repr

/-- Whether the decision gives reasons. -/
inductive Decision where
  | reasoned
  | withoutReasons
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def zmSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article }

/-- K10 čl. 1: 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'. Held to be met when ZM is not such another law. -/
def notOtherwiseProvided : OpenTerm Case :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10Src "čl. 1"
    decidedBy := "the arbitration council, or the court before which its decision is relied on"
    why := "the law does not say whether the special federal law on labour disputes, older than it, is such another law" }

/-- K10 čl. 171 st. 1: 'Odredbe čl. 150. - 155. ovoga zakona prestat će važiti donošenjem posebnog propisa o mirnom rješavanju radnih
sporova.' Read as a regulation adopted after the cantonal law. -/
def ended : Exception Case := { source := k10Src "čl. 171 st. 1", holds := fun s => s.laterSpecialRegulation = true }

/-- ZM čl. 1 st. 1: 'ako drugim zakonom nije drugačije određeno', read as a special law. -/
def specialLaw : Exception Case := { source := zmSrc "čl. 1 st. 1", holds := fun s => s.specialLaw = true }

/-- K10 čl. 155 st. 2 with čl. 154 (quoted above).

Conditions encoded: čl. 1 (open term); a collective dispute entrusted by agreement to a council the parties name; the parties decided that
no reasons are needed. Exception: čl. 171 st. 1. Allowed: a decision with or without reasons. -/
def cantonalWaiver : Norm Case Decision :=
  { source := k10Src "čl. 155 st. 2"
    enacted := 20220921
    scope := fun s => notOtherwiseProvided.Holds s ∧ s.council = .cantonal ∧ s.collectiveDispute = true ∧
      s.entrustedByAgreement = true ∧ s.partiesWaivedReasons = true
    exceptions := [ended]
    deontic := .permission fun _ _ => True }

/-- ZM čl. 20 st. 5 tač. c (quoted above), without the clause of čl. 18 st. 10: the candidate's reading.

Condition encoded: a dispute entrusted by agreement to an arbitration council. Exception: čl. 1 st. 1. Compliant: reasons. -/
def federalReasonsStrict : Norm Case Decision :=
  { source := zmSrc "čl. 20 st. 5"
    enacted := 20210701
    scope := fun s => s.entrustedByAgreement = true
    exceptions := [specialLaw]
    deontic := .duty fun _ d => d = .reasoned }

/-- The same norm with ZM čl. 18 st. 10 (quoted above): on the forming, composition and work of a canton's council it yields to the
cantonal regulation. -/
def federalReasons : Norm Case Decision :=
  { federalReasonsStrict with yields := fun src => src.jurisdiction = .canton "10" }

/-- The federal law leaves the work of a canton's arbitration council to the canton, so the cantonal rule prevails by an express clause, and
no rule points the other way. -/
theorem settled : Settled cantonalWaiver federalReasons := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- The two norms are in no genuine conflict in any case. -/
theorem not_genuine : ¬ GenuineConflict cantonalWaiver federalReasons :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- An employer in Livno and its union, who agreed that the decision need not be reasoned. -/
def witness : Case :=
  { council := .cantonal, collectiveDispute := true, entrustedByAgreement := true, partiesWaivedReasons := true,
    laterSpecialRegulation := false, specialLaw := false }

/-- Control: on the candidate's reading, that čl. 18 st. 10 does not reach the content of the decision, the pair is a genuine conflict (if ZM is
no 'drugi zakon' in čl. 1 of K10). The rejection therefore rests on the reading of čl. 18 st. 10. -/
theorem genuine_if_not_yielding (h : Determined [notOtherwiseProvided] witness) :
    GenuineConflict cantonalWaiver federalReasonsStrict := by
  refine ⟨witness, ⟨⟨⟨h _ (List.mem_singleton.2 rfl), rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, .withoutReasons, trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [cantonalWaiver, ended, witness]
  · simp [federalReasonsStrict, specialLaw, witness]
  · intro h'; cases h'

/-- Control: before a council formed by the federal minister the cantonal rule does not apply, and reasons are due. -/
theorem no_collision_federal_council (s : Case) (h : s.council = .federal) : ¬ Collide cantonalWaiver federalReasonsStrict s := by
  intro hc
  have h' : s.council = .cantonal := hc.1.1.2.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih1534
