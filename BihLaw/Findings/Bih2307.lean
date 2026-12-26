import BihLaw.Defeasible

/-!
# BIH-2307: an appeal on immunity decided on the merits by a ruling (rules of the Constitutional Court of FBiH čl. 58, 39 st. 3) vs by a judgment (law on proceedings before it čl. 29 st. 2)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 58 (heading 'Одлука о меритуму') st. 1: 'Суд ће рјешењем одбити жалбу као неосновану ако утврди да не постоје разлози због којих се
  побија одлука надлежног суда о имунитету.' St. 2: 'Суд ће рјешењем уважити жалбу …'. Čl. 39 st. 3: 'Рјешење доноси … када одлучује о
  имунитету'.
* ZPUS čl. 29 st. 2: 'Уставни суд доноси пресуду кад одлучује о суштини ствари, а у свим другим случајевима доноси рјешење.'

**'Суштина ствари'.** The law uses the words once more, in čl. 26 st. 1: a request is rejected where the Court has no jurisdiction, the applicant is not
authorised, the time limit has passed, the Court has decided already or 'не постоје друге процесне претпоставке за одлучивање о суштини ствари'. So
the law sets the substance against the procedural conditions of a decision: once they are met, what follows is a decision on the substance. A
'захтјев' is every act that starts proceedings before the Court (čl. 6), an appeal on immunity included (čl. 9, chapter VII). The rules agree: they
part the rejection of the appeal (čl. 55) from the 'decision on the merits' (čl. 58). `meritsReached` is that sense. The narrow reading, only the constitutional matter
itself and not an appeal against another court's decision on a question of procedure, is the control `no_collision_if_constitutional_matter_only`.

**No exception for immunity in the law.** Čl. 49 and 50 regulate the parties, the session and the urgency. Čl. 51 leaves 'ближе одредбе' on this
procedure to the rules: closer provisions carry out the law's, they do not replace the form it lays down. The other reading of čl. 51 is the control
`no_conflict_if_article51_frees_form`.

**Priority.** ZPUS čl. 5 st. 2: 'Правила поступка која нису утврђена овим законом прописаће се пословником Уставног суда.' P čl. 1: the rules lay
down the procedure 'која нису прописана Законом'. Both draw the limits of what the rules may regulate; neither says that a rule of the rules gives
way in a given case, so no `yields` is set: a rule beyond those limits is unlawful, which is the defect. The law is the norm to apply
(`law_prevails`). The reading not taken, čl. 1 as a clause giving way to the law, is the control `settled_if_article1_yields`.
-/

namespace BihLaw.Findings.Bih2307

/-- A decision of the Constitutional Court. -/
structure Case where
  /-- It decides an appeal against a competent court's decision on immunity (otherwise another matter within the Court's jurisdiction). -/
  immunityAppeal : Bool
  /-- The procedural conditions are met and the Court decides whether the request or appeal is founded (ZPUS čl. 26 st. 1; P čl. 55, 58). -/
  meritsReached : Bool
  /-- The Court finds that the reasons of the appeal or request exist. -/
  founded : Bool
  deriving Repr

/-- The form of the decision: one decision has one form. -/
inductive Form where
  | judgment
  | ruling
  deriving Repr, DecidableEq

/-- Rules of the Constitutional Court ("P"). -/
def rulesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 40/10, 18/16", article := article }

/-- Law on proceedings before the Constitutional Court ("ZPUS"). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- P čl. 58 st. 1, with čl. 39 st. 3 (quoted above). Conditions: an appeal on immunity, not rejected under čl. 55, whose reasons the Court finds not to
exist. Compliant: a ruling. -/
def rulesNorm : Norm Case Form :=
  { source := rulesSource "čl. 58 st. 1"
    enacted := 20100715
    scope := fun s => s.immunityAppeal = true ∧ s.meritsReached = true ∧ s.founded = false
    deontic := .duty fun _ f => f = .ruling }

/-- ZPUS čl. 29 st. 2 (quoted above), for a given sense of 'суштина ствари'. It governs every decision; a judgment exactly when the Court decides on the
substance. -/
def formRule (substance : Case → Prop) : Norm Case Form :=
  { source := lawSource "čl. 29 st. 2"
    scope := fun _ => True
    deontic := .duty fun s f => f = .judgment ↔ substance s }

/-- ZPUS čl. 29 st. 2 in the sense of čl. 26 st. 1: the procedural conditions are met and the Court decides whether the request is founded. -/
def lawNorm : Norm Case Form := formRule fun s => s.meritsReached = true

/-- A timely, allowed appeal on immunity whose reasons the Court examines and finds not to exist. -/
def witness : Case := { immunityAppeal := true, meritsReached := true, founded := false }

theorem collision : Collide rulesNorm lawNorm witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Form.noConfusion (h.1.symm.trans (h.2.2 rfl))⟩

/-- The witness in words: a party appeals in time against a court's decision on immunity; the Constitutional Court examines the reasons and finds none.
Its rules have it refuse the appeal by ruling; the law has it give a judgment, since it decides on the substance. -/
theorem conflict : GenuineConflict rulesNorm lawNorm :=
  ⟨witness, collision, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails lawNorm rulesNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := rulesNorm) rfl (show Rank.law.Above .bylaw by decide) id id
    collision.2.1 collision.1).2

/-- Control, the reading not taken: P čl. 1 as a clause by which the rules give way to the law. Then the law's norm settles the pair. -/
theorem settled_if_article1_yields :
    Settled lawNorm { rulesNorm with yields := fun src => src.act = "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine" } :=
  ⟨⟨.express, rfl, Or.inl rfl⟩, fun β h => law_prevails.2.2.2 β (by
    cases β with
    | superior => exact ⟨h.1, id⟩
    | _ => exact h)⟩

/-- Control, the narrow reading: 'суштина ствари' only where the Court decides the constitutional matter itself, never on an appeal on immunity.
Then a ruling meets both and nothing collides. -/
theorem no_collision_if_constitutional_matter_only (s : Case) :
    ¬ Collide rulesNorm (formRule fun s => s.meritsReached = true ∧ s.immunityAppeal = false) s :=
  fun h => h.2.2 .ruling ⟨rfl, fun e => Form.noConfusion e, fun e => Bool.noConfusion (h.1.1.1.symm.trans e.2)⟩

/-- Control: ZPUS čl. 51 read as leaving the form to the rules, an exception of čl. 29 for appeals on immunity. Then there is no conflict. -/
theorem no_conflict_if_article51_frees_form :
    ¬ GenuineConflict rulesNorm
      { lawNorm with exceptions := [{ source := lawSource "čl. 51", holds := fun s => s.immunityAppeal = true }] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h.1.1.1.1⟩) h

end BihLaw.Findings.Bih2307
