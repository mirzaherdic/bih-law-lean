import BihLaw.Defeasible

/-!
# BIH-1530, cross-check (MH-1409)

Second formalization, written without reading `BihLaw.Findings.Bih1530` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1409 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca/`.

**Kanton 10**, čl. 128:

* st. 1: an association is representative if it is registered (a), "ako ima potreban broj članova" (b), and is financed mostly from its own sources (c).
* st. 2: "Reprezentativnom udrugom poslodavaca u smislu stavka 1. ovoga članka smatra se udruga poslodavaca čiji članovi upošljavaju najmanje 20%
  ukupnog broja uposlenika u gospodarstvu na području županije."
* st. 3: if no association meets st. 2, the one whose members employ the most. St. 4: a part of the Federation's association is deemed to meet st. 1.
* čl. 130 st. 4: the ministry "donosi rješenje o utvrđivanju reprezentativnosti … ako su ispunjeni uvjeti utvrđeni ovim zakonom".

**Federation**:

* čl. 15 st. 1: for the area of a canton, the conditions of čl. 13 st. 1 tač. a (twelve months of registration) and b (financing); "b) ako njegovi članovi
  zapošljavaju najmanje 15% od ukupnog broja zaposlenih u privredi na području kantona iz najmanje tri područja djelatnosti"; c) premises.
* čl. 17: if no association meets the conditions, the one whose members employ the most. Čl. 19: several may be representative at once.
* čl. 21 st. 2 and 4: the cantonal ministry establishes it "ako su ispunjeni uvjeti utvrđeni ovim zakonom".

**Reading.** 'gospodarstvo' and 'privreda' are the same word in two standards; both shares are of the employees in the economy of the canton. Each st. 4 is a duty
both ways: establish when the conditions of "this law" are met, and not otherwise. The time limits (15 and 30 days) can be met together.

**Čl. 171 st. 2 of the cantonal law**: "Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog propisa o
reprezentativnosti sindikata i udruge poslodavaca." An exception to the cantonal norm (`laterRegulation`). The federal law
(103/21, in force 30. 12. 2021) is older than the cantonal one (10/22, in force 21. 9. 2022): "prestat će važiti donošenjem" speaks of
an act still to be adopted, and čl. 175 orders unions and associations to file their requests under čl. 129 and 130 within six months
of the cantonal law's entry into force, so its legislator did not think them already ended. On the opposite reading the
cantonal norm never applied and nothing collides (`no_conflict_if_ended`).

**Čl. 1 of both laws** leaves room for another law ("ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"; "ako drugim
zakonom nije drugačije određeno"). A third law with its own rule is an exception to both (`thirdLaw`). The federal law does not give way to a
cantonal general labour law: it sets the conditions for a canton itself (čl. 7 st. 2, 8, 14 st. 2, 15). Whether the cantonal law gives way
to the federal one, a special law on this very subject, its text does not say: an `OpenTerm` (`federalLawIsNoOtherLaw`).

*Corrected after the comparison (MH-1409):* the version committed before the first module was opened ("MH-1409: blind formalizations of BIH-1528 to BIH-1531") had no open term. It
considered only that the two clauses reach each other, where neither norm is settled, and missed that the cantonal clause alone
may reach the special federal law; then the cantonal norm does not govern and nothing collides (`no_conflict_if_other_law`). The first module is right to leave
this open. Everything else in the norms, the witness and the collision is as committed blind.

**Same situation.** The federal law applies in the whole Federation and itself regulates representativeness in a canton. The two laws are of different
legal orders, so *lex specialis* and *lex posterior* do not order them. Čl. 34 st. 1 of the federal law ends only čl. 122–136
of the federal Zakon o radu and names no cantonal law.
-/

namespace BihLaw.Findings.Bih1530CrossCheck

open BihLaw

/-- The Kanton 10 law, in the gazette version read (original text). -/
def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- The federal law on representativeness, in the version read (original text). -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca"
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- One request of an employers' association to the cantonal ministry, for the area of the canton. -/
structure Situation where
  inKanton10 : Bool
  registered : Bool
  /-- full months of registration before the request -/
  monthsRegistered : Nat
  /-- financed mostly from membership fees and other own sources -/
  ownFinancing : Bool
  /-- employees of its members, in the economy of the canton -/
  employed : Nat
  /-- all employees in the economy of the canton -/
  employees : Nat
  /-- the areas of activity its members come from (federal čl. 15 st. 1 tač. b) -/
  areas : Nat
  /-- premises and other material conditions for work (federal čl. 15 st. 1 tač. c) -/
  premises : Bool
  /-- no other association's members employ more -/
  largest : Bool
  /-- another association reaches the 20% of K10 čl. 128 st. 2 -/
  anotherReaches20 : Bool
  /-- another association meets all the conditions of federal čl. 15 -/
  anotherMeetsFederal : Bool
  /-- an organisational part of the 'Udruga poslodavaca Federacije' (K10 čl. 128 st. 4) -/
  partOfFederationAssociation : Bool
  /-- a part of, or joined in, a representative association of federal čl. 14 st. 1 or 16 (federal čl. 15 st. 3) -/
  partOfRepresentativeAssociation : Bool
  specialRegulationAdopted : Bool
  thirdLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the cantonal ministry of labour does with the request. -/
inductive Decision where
  /-- 'rješenje o utvrđivanju reprezentativnosti' -/
  | establish
  | refuse
  deriving Repr, DecidableEq

/-- Čl. 1 of either law: another law has its own rule for the case. -/
def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.thirdLawOtherwise = true }

/-- K10 čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno". Held to be met when the federal law on
representativeness is not such another law, so that čl. 122–136 apply beside it. Added after the comparison. -/
def federalLawIsNoOtherLaw : OpenTerm Situation :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10 "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- K10 čl. 171 st. 2: čl. 122–136 have ended because a special regulation on representativeness was adopted. -/
def laterRegulation : Exception Situation :=
  { source := k10 "čl. 171 st. 2", holds := fun s => s.specialRegulationAdopted = true }

/-- K10 čl. 128 st. 2 and 3: "najmanje 20% ukupnog broja uposlenika u gospodarstvu na području županije"; if no association has that, the largest. -/
def cantonalShare (s : Situation) : Bool :=
  decide (20 * s.employees ≤ 100 * s.employed) || (!s.anotherReaches20 && s.largest)

/-- The conditions of K10 čl. 128: st. 1 tač. a and c with the share of st. 2 or 3, or st. 4, which deems all those of st. 1 met. -/
def cantonalMet (s : Situation) : Bool :=
  s.partOfFederationAssociation || (s.registered && s.ownFinancing && cantonalShare s)

/-- The conditions of federal čl. 15 st. 1: tač. a (čl. 13 st. 1 tač. a and b, or čl. 15 st. 3 instead), b and c. -/
def federalOwn (s : Situation) : Bool :=
  (s.partOfRepresentativeAssociation || (s.registered && decide (12 ≤ s.monthsRegistered) && s.ownFinancing)) &&
    decide (15 * s.employees ≤ 100 * s.employed) && decide (3 ≤ s.areas) && s.premises

/-- With čl. 17: if no association meets those conditions, the one whose members employ the most. -/
def federalMet (s : Situation) : Bool := federalOwn s || (!s.anotherMeetsFederal && s.largest)

/-- K10 čl. 130 st. 4: on the request, established exactly when the cantonal conditions are met. -/
def cantonal : Norm Situation Decision :=
  { source := k10 "čl. 130 st. 4"
    enacted := 20220921
    scope := fun s => (s.inKanton10 = true) ∧ federalLawIsNoOtherLaw.Holds s
    exceptions := [laterRegulation, thirdLaw (k10 "čl. 1")]
    deontic := .duty fun s c => c = .establish ↔ cantonalMet s = true }

/-- Federal čl. 21 st. 2 and 4: on the request, established exactly when the federal conditions are met. The law applies in every canton. -/
def federal : Norm Situation Decision :=
  { source := fbih "čl. 21 st. 4"
    enacted := 20211230
    scope := fun _ => True
    exceptions := [thirdLaw (fbih "čl. 1")]
    deontic := .duty fun s c => c = .establish ↔ federalMet s = true }

/-- An association registered for three years, financed by its fees, not a part of a larger one, with premises; its members, from four areas of activity, employ 1700 of the
10000 employees in the economy of Kanton 10. Another association reaches 20%. -/
def witness : Situation :=
  { inKanton10 := true, registered := true, monthsRegistered := 36, ownFinancing := true, employed := 1700, employees := 10000
    areas := 4, premises := true, largest := false, anotherReaches20 := true, anotherMeetsFederal := true
    partOfFederationAssociation := false, partOfRepresentativeAssociation := false
    specialRegulationAdopted := false, thirdLawOtherwise := false }

theorem collide (h₀ : Determined [federalLawIsNoOtherLaw] witness) :
    Collide cantonal federal witness := by
  refine ⟨⟨⟨by simp [witness], h₀ _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨by simp [federal, witness], ?_⟩, ?_⟩
  · simp [cantonal, thirdLaw, laterRegulation, witness]
  · simp [federal, thirdLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- **If** the federal law is no 'drugi zakon' in čl. 1 of the cantonal law: with 17% of the employees the association of the witness is representative under the federal law (15%) and not under the cantonal law (20%, reached by
another association): the ministry must establish its representativeness and must not. -/
theorem conflict (h₀ : Determined [federalLawIsNoOtherLaw] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide h₀, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal norm does not govern and nothing collides. -/
theorem no_conflict_if_other_law (s : Situation) (h : ¬ federalLawIsNoOtherLaw.Holds s) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => h hg.1.1.1.2

/-- Control: once a regulation that čl. 171 st. 2 means is adopted, the cantonal norm governs nothing. -/
theorem no_conflict_if_ended (s : Situation) (h : s.specialRegulationAdopted = true) :
    ¬ GenuineConflictAt cantonal federal s :=
  not_genuine_of_defeated (Or.inl ⟨laterRegulation, by simp [cantonal], h⟩)

/-- Control: where no association reaches 20%, the largest is representative under both laws even with 17%. -/
theorem agree_if_largest :
    let s := { witness with largest := true, anotherReaches20 := false }
    cantonalMet s = true ∧ federalMet s = true := by decide

end BihLaw.Findings.Bih1530CrossCheck
