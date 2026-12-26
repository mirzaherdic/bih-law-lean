import BihLaw.Defeasible

/-!
# BIH-2308: deciding without a hearing whenever the Court sees no need for one (rules of the Constitutional Court of FBiH čl. 13 st. 1, 25) vs only where the law provides for it (law on proceedings before it čl. 18)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 13 st. 1: 'Сједнице Суда одржавају се са јавном расправом и без јавне расправе.' Čl. 25: 'Јавна расправа заказује се када је
  потребно непосредно расправити односно разјаснити питање значајно за доношење одлуке. О потреби одржавања јавне расправе одлучује Суд.'
* ZPUS čl. 18: 'Уставни суд одлучује на расправи у свим случајевима, осим кад је овим законом предвиђено да може одлучивати на сједници без
  расправе.'

**Where 'this law' provides for it.** Čl. 26 st. 1 (rejection of a request: 'на сједници без расправе одлучује о одбацивању захтјева') and, read
generously, čl. 49 st. 2 (an appeal on immunity: the Court 'може одлучити да на сједницу суда позове странке').

**Čl. 27 provides for no such case.** 'О предмету који се разматра на сједници без расправе, прије расправљања и гласања одређени судија излаже
правна питања …, као и приједлог одлуке.' The clause 'који се разматра на сједници без расправе' picks out matters already before such a session and
the sentence says how they are presented; it does not say when the Court *may* decide so, which is what čl. 18 asks ('предвиђено да може
одлучивати'). It has work to do in the cases of čl. 26 and 49. Were it a ground of its own, every matter the Court put before such a session would be
excepted, and the rule 'у свим случајевима' would bind it in none: `article27_reading_empties_the_rule`. That reading is the control
`no_conflict_if_article27_provides`.

**P čl. 25 st. 2** could be read as a power within the law's exceptions only. The words have no such limit, and the Court does not read them so: judgment U-18/24 (2. 10.
2024) decided on the merits under čl. 13 st. 1 and čl. 25 without a hearing. Control: `no_collision_if_within_the_exceptions`.

**Priority.** ZPUS čl. 5 st. 2: 'Правила поступка која нису утврђена овим законом прописаће се пословником Уставног суда.' P čl. 1: the rules lay
down the procedure 'која нису прописана Законом'. Both draw the limits of what the rules may regulate; neither says that a rule of the rules gives
way in a given case, so no `yields` is set: a rule beyond those limits is unlawful, which is the defect. The law is the norm to apply
(`law_prevails`). The reading not taken, čl. 1 as a clause giving way to the law, is the control `settled_if_article1_yields`.
-/

namespace BihLaw.Findings.Bih2308

/-- A matter the Constitutional Court (the full Court) decides. -/
structure Matter where
  /-- The Court rejects the request for want of a procedural condition (ZPUS čl. 26 st. 1). -/
  rejection : Bool
  /-- An appeal against a decision on immunity (ZPUS čl. 49). -/
  immunityAppeal : Bool
  /-- The Court has decided that a hearing is needed to discuss or clarify a question directly (P čl. 25). -/
  courtFoundHearingNeeded : Bool
  deriving Repr

/-- How the Court decides. -/
inductive Manner where
  | atHearing
  | sessionWithoutHearing
  deriving Repr, DecidableEq

/-- Rules of the Constitutional Court ("P"). -/
def rulesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 40/10, 18/16", article := article }

/-- Law on proceedings before the Constitutional Court ("ZPUS"). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- P čl. 25 with čl. 13 st. 1 (quoted above). Condition: the Court has not found a hearing needed. Allowed: deciding at a session without one. -/
def rulesNorm : Norm Matter Manner :=
  { source := rulesSource "čl. 25 st. 2"
    enacted := 20100715
    scope := fun s => s.courtFoundHearingNeeded = false
    deontic := .permission fun _ m => m = .sessionWithoutHearing }

/-- The cases in which the law itself provides for a session without a hearing. -/
def statutoryExceptions : List (Exception Matter) :=
  [{ source := lawSource "čl. 26 st. 1", holds := fun s => s.rejection = true },
   { source := lawSource "čl. 49 st. 2", holds := fun s => s.immunityAppeal = true }]

/-- ZPUS čl. 18 (quoted above). It governs 'all cases', less the exceptions. Compliant: at a hearing. -/
def lawNorm : Norm Matter Manner :=
  { source := lawSource "čl. 18"
    scope := fun _ => True
    exceptions := statutoryExceptions
    deontic := .duty fun _ m => m = .atHearing }

/-- An admissible request for the review of a law; the Court sees no need for a hearing. -/
def witness : Matter := { rejection := false, immunityAppeal := false, courtFoundHearingNeeded := false }

theorem collision : Collide rulesNorm lawNorm witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, ?_⟩, .sessionWithoutHearing, rfl, fun h => Manner.noConfusion h⟩
  intro e he
  simp only [lawNorm, statutoryExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

/-- The witness in words: the Prime Minister asks for the review of a law, the request is admissible and no fact is disputed, so the Court sees no need for a hearing and
decides on the merits at a session without one. The rules allow that. The law has the Court decide at a hearing: it is neither a rejection nor an
appeal on immunity. -/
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

/-- ZPUS čl. 18 with čl. 27 as a further ground: every matter the Court puts before a session without a hearing, that is, finds to need none. -/
def lawNormWithArticle27 : Norm Matter Manner :=
  { lawNorm with exceptions :=
      { source := lawSource "čl. 27", holds := fun s => s.courtFoundHearingNeeded = false } :: statutoryExceptions }

/-- Control, the reading not taken: if čl. 27 provided for such sessions, there would be no conflict. -/
theorem no_conflict_if_article27_provides : ¬ GenuineConflict rulesNorm lawNormWithArticle27 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h.1.1.1⟩) h

/-- Why it is not taken: čl. 18 would then ask for a hearing only where the Court had already found one needed. -/
theorem article27_reading_empties_the_rule (s : Matter) (h : lawNormWithArticle27.applies s) : s.courtFoundHearingNeeded = true := by
  have := h.2 _ (List.Mem.head _)
  cases hs : s.courtFoundHearingNeeded with
  | true => rfl
  | false => exact absurd hs this

/-- Control: P čl. 25 read as a power within the law's exceptions only never meets čl. 18. -/
theorem no_collision_if_within_the_exceptions (s : Matter) :
    ¬ Collide { rulesNorm with scope := fun s => s.courtFoundHearingNeeded = false ∧ (s.rejection = true ∨ s.immunityAppeal = true) }
      lawNorm s := by
  intro h
  rcases h.1.1.2 with hr | hi
  · exact h.2.1.2 _ (List.Mem.head _) hr
  · exact h.2.1.2 _ (List.Mem.tail _ (List.Mem.head _)) hi

end BihLaw.Findings.Bih2308
