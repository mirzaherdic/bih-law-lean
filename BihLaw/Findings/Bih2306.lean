import BihLaw.Defeasible

/-!
# BIH-2306: the removal of the President decided by a ruling (rules of the Constitutional Court of FBiH čl. 39 st. 3) vs by a judgment (law on proceedings before it čl. 47)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 39 st. 3: 'Рјешење доноси ако одлучује о смјени Предсједника односно Потпредсједника Федерације, …'
* ZPUS čl. 47: 'Уставни суд ће пресудом одлучити о смјењивању Предсједника, односно Потпредсједника Федерације или одбити неоснован захтјев за
  смјењивање.'
* The two forms exclude each other: ZPUS čl. 29 st. 1 and 2 ('пресуде и рјешења'; a judgment in some cases, 'у свим другим случајевима'
  a ruling); P čl. 39 st. 1 to 3.

**Period.** The words on the removal are confirmed only up to 1. 11. 2023 (ruling U-32/23, which quotes them after 26/23). A ruling of 12. 2. 2026
(U-29/25) quotes the paragraph without them. The rule is therefore written for 15. 7. 2010 (P čl. 65) to 1. 11. 2023, and nothing is claimed about
later days: the finding is not to be certified as a conflict in force before the text of 37/24 and 98/25 is read.

**Priority.** ZPUS čl. 5 st. 2: 'Правила поступка која нису утврђена овим законом прописаће се пословником Уставног суда.' P čl. 1: the rules lay
down the procedure 'која нису прописана Законом'. Both draw the limits of what the rules may regulate; neither says that a rule of the rules gives
way in a given case, so no `yields` is set: a rule beyond those limits is unlawful, which is the defect. The law is the norm to apply
(`law_prevails`). The reading not taken, čl. 1 as a clause giving way to the law, is the control `settled_if_article1_yields`.
-/

namespace BihLaw.Findings.Bih2306

/-- The Constitutional Court decides on a request to remove the President or a Vice-President of the Federation. -/
structure Removal where
  /-- The Court removes the President or Vice-President (otherwise it refuses the request as unfounded). -/
  removes : Bool
  /-- The day of the decision, `YYYYMMDD`. -/
  day : Nat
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

/-- P čl. 39 st. 3 (quoted above). Condition: a decision on the removal, in the period in which the words are confirmed. Compliant: a ruling. -/
def rulesNorm : Norm Removal Form :=
  { source := rulesSource "čl. 39 st. 3"
    enacted := 20100715
    scope := fun s => 20100715 ≤ s.day ∧ s.day ≤ 20231101
    deontic := .duty fun _ f => f = .ruling }

/-- ZPUS čl. 47 (quoted above). Condition, read narrowly: the Court removes. ('Пресудом' may govern the refusal too; the witness needs only the
removal.) Compliant: a judgment. -/
def lawNorm : Norm Removal Form :=
  { source := lawSource "čl. 47"
    scope := fun s => s.removes = true
    deontic := .duty fun _ f => f = .judgment }

/-- The Court removes the President on 1. 3. 2023. -/
def witness : Removal := { removes := true, day := 20230301 }

theorem collision : Collide rulesNorm lawNorm witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Form.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: in March 2023 the Court finds a request to remove the President founded and removes the President. Its rules have it decide by ruling,
the law by judgment. -/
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

/-- Control: a request refused as unfounded is outside ZPUS čl. 47 read narrowly, so nothing collides there. -/
theorem no_collision_if_refused (s : Removal) (h : s.removes = false) : ¬ Collide rulesNorm lawNorm s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih2306
