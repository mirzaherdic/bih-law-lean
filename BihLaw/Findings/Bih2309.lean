import BihLaw.Defeasible

/-!
# BIH-2309: the secretary and advisers attend the session (rules of the Constitutional Court of FBiH čl. 14) vs only judges and the record keeper are present when it decides (law on proceedings before it čl. 28 st. 2)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 14: 'Сједници Суда присуствује секретар Суда и савјетници Суда који су радили на предметима, а према потреби и други стручни радници …'
* P čl. 18 and 19 st. 1: at the session the rapporteur presents the case, the judges speak, and 'Послије завршеног расправљања, Суд приступа
  гласању и доноси одлуку.' The decision is part of the session.
* ZPUS čl. 28 st. 2: 'Приликом одлучивања сједници присуствују само судије и записничар.'

**The secretary is not the record keeper.** P čl. 24 st. 2 has the minutes signed by the president, 'секретар Суда, преводилац … и записничар':
two persons. (After a hearing the record keeper is an adviser, čl. 36 st. 6; so the proof rests on the secretary, not on an adviser.)

**Does attending the session include the decision?** Čl. 14 sets no part of the session aside. Where the rules mean the law's narrow circle or
have someone leave, they say so: čl. 36 st. 5 (the session after a hearing: 'судије које су учествовале у расправи и записничар'), čl. 56 st. 2 (the
session goes on 'без присутности странака'). So čl. 14 is read as attendance at the whole session. The text does not say it in terms: if attending the discussion is enough,
the secretary leaves for the vote and meets both (`no_clash_if_discussion_is_enough`). The case after a hearing, which čl. 36 st. 5
takes for itself, is left out by an exception.

**Priority.** ZPUS čl. 5 st. 2: 'Правила поступка која нису утврђена овим законом прописаће се пословником Уставног суда.' P čl. 1: the rules lay
down the procedure 'која нису прописана Законом'. Both draw the limits of what the rules may regulate; neither says that a rule of the rules gives
way in a given case, so no `yields` is set: a rule beyond those limits is unlawful, which is the defect. The law is the norm to apply
(`law_prevails`). The reading not taken, čl. 1 as a clause giving way to the law, is the control `settled_if_article1_yields`.
-/

namespace BihLaw.Findings.Bih2309

/-- A session of the Constitutional Court. -/
structure Session where
  /-- It is the separate session for deliberation and voting after a public hearing (P čl. 36). -/
  afterHearing : Bool
  /-- The Court votes and decides at it (P čl. 19). -/
  courtDecides : Bool
  deriving Repr

inductive Part where
  | discussion
  | decision
  deriving Repr, DecidableEq

inductive Person where
  | judge
  | recordKeeper
  /-- The secretary of the Court, who is not the record keeper (P čl. 24 st. 2). -/
  | secretary
  /-- An adviser who worked on the case and does not keep the record. -/
  | adviser
  deriving Repr, DecidableEq

/-- Who is present in which part of the session. -/
abbrev Attendance := Part → Person → Prop

/-- Rules of the Constitutional Court ("P"). -/
def rulesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 40/10, 18/16", article := article }

/-- Law on proceedings before the Constitutional Court ("ZPUS"). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- P čl. 36 st. 5: the session after a hearing has a circle of its own. -/
def afterHearingRule : Exception Session :=
  { source := rulesSource "čl. 36 st. 5", holds := fun s => s.afterHearing = true }

/-- P čl. 14 (quoted above). Condition: a session of the Court, less the exception. Compliant: the secretary and the advisers on the case attend all of it;
the decision is a part of it only where the Court decides. -/
def rulesNorm : Norm Session Attendance :=
  { source := rulesSource "čl. 14"
    enacted := 20100715
    scope := fun _ => True
    exceptions := [afterHearingRule]
    deontic := .duty fun s c => ∀ part, (part = .decision → s.courtDecides = true) → c part .secretary ∧ c part .adviser }

/-- ZPUS čl. 28 st. 2 (quoted above). Condition: the Court decides. Compliant: during the decision nobody but judges and the record keeper is there. -/
def lawNorm : Norm Session Attendance :=
  { source := lawSource "čl. 28 st. 2"
    scope := fun s => s.courtDecides = true
    deontic := .duty fun _ c => ∀ p, c .decision p → p = .judge ∨ p = .recordKeeper }

/-- A session held without a hearing at which the Court votes and decides. -/
def witness : Session := { afterHearing := false, courtDecides := true }

theorem collision : Collide rulesNorm lawNorm witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp only [rulesNorm, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro c h
    rcases h.2 .secretary (h.1 .decision fun _ => rfl).1 with h | h <;> exact Person.noConfusion h

/-- The witness in words: at a session without a hearing the rapporteur presents the case, the judges discuss it, vote and decide. The rules have the
secretary attend the session; the law lets only the judges and the record keeper be there when the Court decides. -/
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

/-- Control, the narrower reading: if čl. 14 is met by attending the discussion, a secretary and advisers who leave for the vote meet both. -/
theorem no_clash_if_discussion_is_enough :
    ∃ c : Attendance, (c .discussion .secretary ∧ c .discussion .adviser) ∧ ∀ p, c .decision p → p = .judge ∨ p = .recordKeeper :=
  ⟨fun part p => part = .discussion ∨ p = .judge ∨ p = .recordKeeper, ⟨Or.inl rfl, Or.inl rfl⟩,
    fun _ h => h.resolve_left fun e => Part.noConfusion e⟩

/-- Control: after a hearing the rules follow the law's circle and nothing collides. -/
theorem no_collision_after_hearing (s : Session) (h : s.afterHearing = true) : ¬ Collide rulesNorm lawNorm s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih2309
