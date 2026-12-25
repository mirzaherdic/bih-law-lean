import BihLaw.Defeasible

/-!
# BIH-1531, cross-check (MH-1409)

Second formalization, written without reading `BihLaw.Findings.Bih1531` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1409 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca/`.

**Kanton 10**, čl. 128:

* st. 1: "Udruga poslodavaca smatra se reprezentativnom: a. ako je upisana u registar sukladno zakonu; b. ako ima potreban broj članova; c. ako se financira
  pretežno iz članarina i drugih vlastitih izvora."; st. 2: at least 20% of the employees in the economy; st. 3: otherwise the largest.
* st. 4: "Ukoliko je udruga poslodavaca županije organizacijski dio Udruge poslodavaca Federacije, smatra se da ispunjava uvjete iz stavka 1. ovoga članka."
* čl. 130 st. 4: the ministry "donosi rješenje o utvrđivanju reprezentativnosti … ako su ispunjeni uvjeti utvrđeni ovim zakonom".

**Federation**, čl. 15:

* st. 1: for the area of a canton, a) the conditions of čl. 13 st. 1 tač. a and b (registration for twelve months, financing), b) at least 15% of the employees in
  the economy of the canton from at least three areas of activity, c) premises.
* st. 3: "Ukoliko je udruženje poslodavaca kantona organizacioni dio ili je udruženo u reprezentativno udruženje poslodavaca iz člana 14. stav (1) i člana 16. ovog
  zakona, smatra se da ispunjava uvjete iz člana 13. stav (1) tač. a) i b) ovog zakona." The share of tač. b stays.
* st. 2: in the procedure that membership is considered "pored kriterija iz stava (1)": beside them, not instead of them.
* čl. 17: if no association meets the conditions, the largest. Čl. 21 st. 2 and 4: established "ako su ispunjeni uvjeti utvrđeni ovim zakonom".

**Reading.** K10 st. 4 deems the conditions of st. 1 met without leaving any out: tač. b too, "potreban broj članova", which st. 2 measures ("u smislu
stavka 1."). An association that meets st. 1 "smatra se reprezentativnom". If st. 2 were a condition of its own that st. 4 does not reach, the witness
would be refused under both laws (`no_collision_on_the_narrow_reading`); the words of st. 1 tač. b and st. 2 do not support that. Each st. 4 of the articles on
the decision is a duty both ways. The time limits (15 and 30 days) can be met together.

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

namespace BihLaw.Findings.Bih1531CrossCheck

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

/-- The cantonal part of the Federation's association, itself representative under čl. 16. Its members employ 500 of the 10000 employees in the economy of
Kanton 10 (5%). Another association employs more and meets the conditions of both laws. -/
def witness : Situation :=
  { inKanton10 := true, registered := true, monthsRegistered := 36, ownFinancing := true, employed := 500, employees := 10000
    areas := 4, premises := true, largest := false, anotherReaches20 := true, anotherMeetsFederal := true
    partOfFederationAssociation := true, partOfRepresentativeAssociation := true
    specialRegulationAdopted := false, thirdLawOtherwise := false }

theorem collide (h₀ : Determined [federalLawIsNoOtherLaw] witness) :
    Collide cantonal federal witness := by
  refine ⟨⟨⟨by simp [witness], h₀ _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨by simp [federal, witness], ?_⟩, ?_⟩
  · simp [cantonal, thirdLaw, laterRegulation, witness]
  · simp [federal, thirdLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- **If** the federal law is no 'drugi zakon' in čl. 1 of the cantonal law: the cantonal law deems the association of the witness to meet every condition; the federal law spares it only those of registration and financing, and it
has 5% of the employees instead of 15%: the ministry must establish its representativeness and must not. -/
theorem conflict (h₀ : Determined [federalLawIsNoOtherLaw] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide h₀, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal norm does not govern and nothing collides. -/
theorem no_conflict_if_other_law (s : Situation) (h : ¬ federalLawIsNoOtherLaw.Holds s) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => h hg.1.1.1.2

/-- Control: once a regulation that čl. 171 st. 2 means is adopted, the cantonal norm governs nothing. -/
theorem no_conflict_if_ended (s : Situation) (h : s.specialRegulationAdopted = true) :
    ¬ GenuineConflictAt cantonal federal s :=
  not_genuine_of_defeated (Or.inl ⟨laterRegulation, by simp [cantonal], h⟩)

/-- K10 čl. 128 st. 4 read as sparing only registration and financing, with the share of st. 2 or 3 still required. -/
def cantonalMetNarrow (s : Situation) : Bool :=
  (s.partOfFederationAssociation || (s.registered && s.ownFinancing)) && cantonalShare s

/-- Control: on that reading the association of the witness is refused under both laws. -/
theorem no_collision_on_the_narrow_reading :
    cantonalMetNarrow witness = false ∧ federalMet witness = false := by decide

end BihLaw.Findings.Bih1531CrossCheck
