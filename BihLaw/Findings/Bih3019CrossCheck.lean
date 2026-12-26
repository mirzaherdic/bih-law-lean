import BihLaw.Defeasible

/-!
# BIH-3019, cross-check (MH-2384)

Written from the claim and the articles' text, before the first formalization was opened.

Both constitutions send a disputed act to the Constitutional Court of the Federation, which decides finally whether
it 'relates to a vital national interest'. The conduct is that decision. The question is what the list of vital
interests contains when the act concerns none of its eight named subjects, but two thirds of a club consider the
question vital.

Changed after the comparison: whether an act touches one of the eight named interests was a plain field (`subject`) of
the act; it is now the open term `namedInterest`, as in the first module, because only the Court can determine it.
-/

namespace BihLaw.Findings.Bih3019CrossCheck

/-- A law, other regulation or act before a cantonal assembly. -/
structure Act where
  /-- The assembly is that of Srednjobosanski kanton. -/
  inSbkAssembly : Bool
  /-- Day of the decision, `YYYYMMDD`. -/
  date : Nat
  /-- Members of the club of a constituent people that invokes the interest. -/
  clubSize : Nat
  /-- How many of them consider the question one of vital national interest. -/
  clubInFavour : Nat
  /-- The majority inside each represented club was reached (then the act is adopted and nothing goes to the Court). -/
  majorityInEachClub : Bool
  deriving Repr

/-- The act touches one of the eight interests both lists name. -/
def namedInterest : OpenTerm Act where
  term := "odnosi li se zakon, drugi propis ili akt na vitalni nacionalni interes konstitutivnog naroda"
  source :=
    { jurisdiction := .canton "Srednjobosanski"
      rank := .constitution
      act := "Ustav Srednjobosanskog kantona"
      gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
      article := "čl. 39 st. 2" }
  decidedBy := "the Constitutional Court of the Federation of BiH"
  why := "whether an act touches an interest as wide as 'identitet jednog konstitutivnog naroda' is weighed in each case"

/-- 'dvotrećinska većina jednog od klubova'. -/
def TwoThirds (s : Act) : Prop := 0 < s.clubSize ∧ 2 * s.clubSize ≤ 3 * s.clubInFavour

/-- The case is before the Court: two thirds of a club declared the interest (canton čl. 39 st. 1; Federation
čl. V.7b st. 1) and the majority in each club could not be reached (canton čl. 39 st. 2; Federation čl. V.7b st. 2). -/
def BeforeCourt (s : Act) : Prop := TwoThirds s ∧ s.majorityInEachClub = false

/-- The Court's final decision: `vital` = the act relates to a vital national interest, so it counts as not adopted
(canton čl. 39 st. 3; Federation čl. V.7b st. 4); otherwise it counts as adopted (čl. 39 st. 5; čl. V.7b st. 5). -/
inductive Decision where
  | vital
  | notVital
  deriving Repr, DecidableEq

/-- Canton čl. 38 st. 1: 'Listu vitalnih nacionalnih interesa konstitutivnih naroda u Skupštini Kantona čine: … - i
druga pitanja ako tako smatra dvotrećinska većina jednog od klubova zastupnika konstitutivnih naroda u Skupštini
Kantona'. Čl. 39 st. 2 and 3: the Court decides whether the act relates to such an interest. A question outside the
eight subjects is on the list as soon as two thirds of a club consider it so. -/
def cantonList : Norm Act Decision where
  source :=
    { jurisdiction := .canton "Srednjobosanski"
      rank := .constitution
      act := "Ustav Srednjobosanskog kantona"
      gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
      article := "čl. 38 st. 1, čl. 39 st. 1-3" }
  scope := fun s => s.inSbkAssembly = true ∧ BeforeCourt s
  deontic := .duty fun _ d => d = .vital

/-- Federation čl. V.7a tač. 1: 'Lista vitalnih nacionalnih interesa koji se štite u kantonima identična je listi
sadržanoj u članu IV.5.17.a. ovog ustava'. Čl. IV.A.17a: 'Vitalni nacionalni interesi konstitutivnih naroda su
definirani na slijedeći način', eight subjects. Its last words, 'i druga pitanja koja bi se tretirala kao pitanja od
vitalnog nacionalnog interesa, ukoliko tako smatra 2/3 jednog od klubova', 'briše se' (Amendment CXVI, 79/22, in force
5 October 2022). Čl. V.7b st. 2, 4 and 5: the Court decides. The definition is closed: a question outside the eight
subjects is not a vital interest, whatever a club considers. The rule binds every canton ('u kantonima'; čl. V.4:
'Ustavi kantona moraju biti u skladu sa ovim ustavom'). -/
def federationList : Norm Act Decision where
  source :=
    { jurisdiction := .fbih
      rank := .constitution
      act := "Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22, 80/22"
      article := "čl. V.7a tač. 1, čl. IV.A.17a (Amandman CXVI), čl. V.7b st. 2, 4 i 5" }
  enacted := 20221005
  scope := fun s => 20221005 ≤ s.date ∧ BeforeCourt s
  deontic := .duty fun s d => d = .vital ↔ namedInterest.Holds s

/-- An act of 2026; four of the five members of one club consider it vital;
one club withholds its majority. -/
def witness : Act :=
  { inSbkAssembly := true, date := 20260601, clubSize := 5, clubInFavour := 4,
    majorityInEachClub := false }

/-- **The conflict.** The Assembly of Srednjobosanski kanton has before it an act that, as the Court
finds (the hypothesis), touches none of the eight named interests. Four of five members of a club declare it a vital interest and the majority in each club fails,
so the Court decides. By čl. 38 st. 1 of the canton's Constitution the question is on the list because the club says
so; by čl. V.7a of the Federation's, whose list lost that clause in 2022, it is not. The Court cannot decide both.
The constitutions belong to two legal orders and neither gives way in its text, so no reconciling rule settles it. -/
theorem conflict (h : ¬ namedInterest.Holds witness) : GenuineConflict cantonList federationList := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · exact ⟨rfl, ⟨by decide, by decide⟩, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, ⟨by decide, by decide⟩, rfl⟩
  · intro e he; cases he
  · intro d hd
    exact h (hd.2.1 hd.1)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: where the act touches one of the eight interests both lists name, the two norms never collide. -/
theorem no_collision_on_named_interest (s : Act) (h : namedInterest.Holds s) :
    ¬ Collide cantonList federationList s :=
  fun ⟨_, _, hc⟩ => hc .vital ⟨rfl, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- Control: before 5 October 2022 the Federation's list had the same clause, and the closed list does not apply. -/
theorem no_collision_before_amendment (s : Act) (h : s.date < 20221005) :
    ¬ Collide cantonList federationList s :=
  fun hc => absurd hc.2.1.1.1 (Nat.not_le_of_lt h)

end BihLaw.Findings.Bih3019CrossCheck
