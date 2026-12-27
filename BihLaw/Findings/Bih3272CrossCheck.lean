import BihLaw.Defeasible

/-!
# BIH-3272, cross-check (MH-2413): the list of vital national interests in the Assembly of the Posavina canton

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Situation: an act before the canton's Assembly in the procedure of čl. 54c (FBiH čl. V.7b): two thirds of a club decided that it concerns a vital national
interest, the majorities in the clubs were not reached, and the question is before the Constitutional Court of the Federation, which gives 'konačnu odluku o
tome odnosi li se dati zakon, propis ili akt na vitalni interes konstitutivnog naroda'. Conduct (`Bool`): the Court decides that it does. If so the act 'se
smatra neusvojenim' (čl. 54c st. 3; V.7b st. 4), if not 'usvojenim' (čl. 54c st. 4; V.7b st. 5).

Both texts have the same eight subjects. Whether an act touches one of them is for the Court to say: an open term, which the theorem assumes not met. (The module as
committed before the comparison had it as a plain field; it was made an open term afterwards, as in the first module and in BIH-3019.)

No clause settles the pair. Čl. V.4 of the Federation's constitution ('Ustavi kantona moraju biti u skladu sa ovim ustavom') puts it above the canton's:
*lex superior*, which does not reconcile. The decision of the High Representative gives the amendments priority over 'nekonzistentne odredbe zakona, propisa i akata' (st. 2),
which points the same way and orders those acts to be aligned.
-/

namespace BihLaw.Findings.Bih3272CrossCheck

structure Proceeding where
  /-- Two thirds of the members of a club consider the question one of vital national interest and so decided (čl. 54a, last item; čl. 54c st. 1; V.7b st. 1). -/
  clubTwoThirds : Bool
  /-- The majority within each club was not reached and the question was sent to the Court (čl. 54c st. 2; V.7b st. 2). -/
  beforeCourt : Bool
  deriving Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske"
    gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22, 80/22 (ispravka), 31/23"
    article := article }

/-- The act touches one of the eight subjects both lists name: representation, the identity of a people, constitutional amendments, the organisation of public
authorities, rights in decision making, education with religion, language and culture, territorial organisation, public information. -/
def listed : OpenTerm Proceeding :=
  { term := "odnosi li se dati zakon, propis ili akt na vitalni interes konstitutivnog naroda"
    source := cantonal "čl. 54c st. 2"
    decidedBy := "the Constitutional Court of the Federation"
    why := "subjects as wide as 'identitet jednog konstitutivnog naroda' have no measure in the text; the Court weighs each act" }

/-- The conditions of the procedure, the same in both texts. -/
def inProcedure (s : Proceeding) : Prop := s.clubTwoThirds = true ∧ s.beforeCourt = true

/-- What the canton's list calls a vital national interest: čl. 54a, the eight subjects 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog
interesa ukoliko tako smatra 2/3 jednog od klubova zastupnika konstitutivnih naroda u Skupštini'. -/
def onCantonalList (s : Proceeding) : Prop := listed.Holds s ∨ s.clubTwoThirds = true

/-- What the Federation's list calls one: čl. V.7a tač. 1, 'Lista vitalnih nacionalnih interesa koji se štite u kantonima identična je listi sadržanoj u članu
IV.5.17.a. ovog ustava', now čl. IV.A.17a. Amendment CXVI deleted 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa, ukoliko
tako smatra 2/3 jednog od klubova delegata …'; the eight subjects remain. The reference is to the list 'ovog ustava', so to its text in force. -/
def onFederalList (s : Proceeding) : Prop := listed.Holds s

/-- Čl. 54a with čl. 54c st. 1 to 4: the Court finds a vital national interest exactly where čl. 54a names one. Čl. 54a in the words of Amendment XXIX (18/21), in force
at midnight on 16. 12. 2021 (čl. 86). -/
def cantonalList : Norm Proceeding Bool :=
  { source := cantonal "čl. 54a, čl. 54c st. 3"
    enacted := 20211216
    scope := inProcedure
    deontic := .duty fun s c => c = true ↔ onCantonalList s }

/-- Čl. V.7a tač. 1 with čl. V.7b st. 1 to 5 and čl. IV.A.17a as Amendment CXVI left it (79/22 of 5. 10. 2022, in force at once). `outranks`: čl. V.4, 'Ustavi kantona moraju
biti u skladu sa ovim ustavom'. -/
def federalList : Norm Proceeding Bool :=
  { source := federal "čl. V.7a tač. 1, čl. V.7b st. 5, čl. IV.A.17a (Amandman CXVI)"
    enacted := 20221005
    scope := inProcedure
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s c => c = true ↔ onFederalList s }

/-- An act on none of the eight subjects (say, on the upkeep of local roads), which two thirds of a club nevertheless consider a question of vital national interest. -/
def witness : Proceeding := { clubTwoThirds := true, beforeCourt := true }

theorem unsettled : ¬ Settled cantonalList federalList ∧ ¬ Settled federalList cantonalList :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** By čl. 54a the club's view makes the question one of vital national interest, so the act falls; by čl. V.7a the canton's list ends with the eight
subjects, so the act is adopted. The Court cannot decide both. Assumes that the Court finds none of the eight subjects touched. -/
theorem conflict (hn : ¬ listed.Holds witness) : GenuineConflict cantonalList federalList := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c hc
  exact hn (hc.2.1 (hc.1.2 (Or.inr rfl)))

/-- The Federation's constitution is the one to apply. -/
theorem federal_prevails : Prevails federalList cantonalList witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.superior, Or.inr (Or.inr ⟨"Posavski", rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The same list when the club's view only allows the Court to find a vital national interest and does not bind it. -/
def cantonalListPermissive : Norm Proceeding Bool :=
  { cantonalList with deontic := .permission fun s c => c = true ∧ onCantonalList s }

/-- Control: čl. 54c st. 2 and 4 leave the 'final decision' to the Court. Read so that the club's view does not bind the Court, čl. 54a still lets it find what čl. V.7a
rules out: the conflict stays. -/
theorem conflict_if_court_free (hn : ¬ listed.Holds witness) : GenuineConflict cantonalListPermissive federalList :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    true, ⟨rfl, Or.inr rfl⟩, fun h => hn (h.1 rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an act on one of the eight subjects is a vital national interest under both lists. -/
theorem no_collision_if_listed (s : Proceeding) (h : listed.Holds s) : ¬ Collide cantonalList federalList s :=
  fun hc => hc.2.2 true ⟨⟨fun _ => Or.inl h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- The Federation's list before Amendment CXVI, or if čl. V.7a kept pointing to it. -/
def federalListBefore2022 : Norm Proceeding Bool :=
  { federalList with deontic := .duty fun s c => c = true ↔ onCantonalList s }

/-- Control: with the clause Amendment CXVI deleted, the two lists were the same and nothing collided. -/
theorem no_collision_before_amendment (s : Proceeding) : ¬ Collide cantonalList federalListBefore2022 s := by
  intro hc
  have hl : onCantonalList s := Or.inr hc.1.1.1
  exact hc.2.2 true ⟨⟨fun _ => hl, fun _ => rfl⟩, ⟨fun _ => hl, fun _ => rfl⟩⟩

end BihLaw.Findings.Bih3272CrossCheck
