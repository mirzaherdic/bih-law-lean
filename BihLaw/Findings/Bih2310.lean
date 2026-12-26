import BihLaw.Defeasible

/-!
# BIH-2310: inspection of the rapporteur's report in the case file, forbidden to the parties (rules of the Constitutional Court of FBiH čl. 7 st. 1) vs allowed for all documents of the case but secrets (law on proceedings before it čl. 11 st. 1)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 7 st. 1: 'Странке у поступку и друга заинтересована лица не могу вршити увид у реферате, нацрте пресуда, одлука, рјешења и мишљења
  као и друге акте који су припремљени за одлучивање.'
* P čl. 30: the rapporteur must before the hearing 'припреми и у списе предмета уложи писани реферат'.
* ZPUS čl. 11 st. 1: 'Странке у поступку и друга заинтересована лица могу у току поступка извршити увид у акте предмета, осим у акте који су
  одређени као тајна у смислу члана 3. овог закона.' St. 2: the secretary approves the inspection; it takes place in the Court's premises before
  an authorised worker.

**Is the report one of the 'акти предмета'?** The rules treat it so. Čl. 30 puts it in the case file. Čl. 5 st. 1 item 4 has the parties inspect 'акте предмета,
осим у случајевима наведеним у чл. 3. и 11. став 1. Закона и члану 7. став 1. Пословника', and čl. 7 st. 2 speaks of copies of 'аката из предмета, осим
оних који се, према члану 11. став 1. Закона и ставу 1. овог члана, не могу давати на увид': the documents of čl. 7 st. 1 are taken out of the documents of the
case, beside the law's own exception. That is an exception the law does not have. The narrow reading, only what the parties and
other bodies submitted, is the control `no_collision_if_internal_papers_are_outside`. Drafts, which no provision puts in the file, are not claimed.

**Secrecy.** ZPUS čl. 3 st. 2 closes the deliberation and voting to the public and lets the Court exclude the public over a 'државне, војне или друге
законом или другим прописима одређене тајне'. Čl. 11 excepts documents 'одређени као тајна': a designation. The report of čl. 30 is prepared before
the hearing, and čl. 7 st. 1 designates nothing as secret. If every report counted as such a secret, nothing would collide: the control
`no_conflict_if_reports_are_secret`.

**Priority.** ZPUS čl. 5 st. 2: 'Правила поступка која нису утврђена овим законом прописаће се пословником Уставног суда.' P čl. 1: the rules lay
down the procedure 'која нису прописана Законом'. Both draw the limits of what the rules may regulate; neither says that a rule of the rules gives
way in a given case, so no `yields` is set: a rule beyond those limits is unlawful, which is the defect. The law is the norm to apply
(`law_prevails`). The reading not taken, čl. 1 as a clause giving way to the law, is the control `settled_if_article1_yields`.
-/

namespace BihLaw.Findings.Bih2310

/-- A party to pending proceedings (or another interested person) and one document. -/
structure Request where
  /-- The proceedings are pending ('у току поступка'). -/
  pending : Bool
  /-- The document lies in the case file. -/
  inFile : Bool
  /-- It is a report, a draft or another document prepared for deciding (P čl. 7 st. 1). -/
  preparedForDeciding : Bool
  /-- It is designated as secret in the sense of ZPUS čl. 3. -/
  designatedSecret : Bool
  deriving Repr

/-- What the person does. -/
inductive Conduct where
  /-- Inspects the document as ZPUS čl. 11 st. 2 lays down: approved by the secretary, in the Court's premises, before an authorised worker. -/
  | inspects
  | doesNotInspect
  deriving Repr, DecidableEq

/-- Rules of the Constitutional Court ("P"). -/
def rulesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 40/10, 18/16", article := article }

/-- Law on proceedings before the Constitutional Court ("ZPUS"). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- ZPUS čl. 11 st. 1 (quoted above). Conditions: pending proceedings, a document of the case; exception: one designated as secret. Allowed:
inspection in the manner of st. 2. -/
def lawNorm : Norm Request Conduct :=
  { source := lawSource "čl. 11 st. 1"
    scope := fun s => s.pending = true ∧ s.inFile = true
    exceptions := [{ source := lawSource "čl. 11 st. 1, 3 st. 2", holds := fun s => s.designatedSecret = true }]
    deontic := .permission fun _ c => c = .inspects }

/-- P čl. 7 st. 1 (quoted above). Condition: a report, a draft or another document prepared for deciding. Compliant: no inspection. -/
def rulesNorm : Norm Request Conduct :=
  { source := rulesSource "čl. 7 st. 1"
    enacted := 20100715
    scope := fun s => s.preparedForDeciding = true
    deontic := .duty fun _ c => c = .doesNotInspect }

/-- The rapporteur's written report, put in the file before the hearing (P čl. 30) and not designated as secret. -/
def witness : Request := { pending := true, inFile := true, preparedForDeciding := true, designatedSecret := false }

theorem collision : Collide lawNorm rulesNorm witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, .inspects, rfl, fun h => Conduct.noConfusion h⟩
  intro e he
  simp only [lawNorm, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

/-- The witness in words: eight days before the hearing the rapporteur puts the written report in the case file; nothing in the file is designated as secret.
A party asks to inspect it. The law lets the party do so; the rules forbid it. -/
theorem conflict : GenuineConflict lawNorm rulesNorm :=
  ⟨witness, collision, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails lawNorm rulesNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := rulesNorm) rfl (show Rank.law.Above .bylaw by decide) id id
    collision.1 collision.2.1).2

/-- Control, the reading not taken: P čl. 1 as a clause by which the rules give way to the law. Then the law's norm settles the pair. -/
theorem settled_if_article1_yields :
    Settled lawNorm { rulesNorm with yields := fun src => src.act = "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine" } :=
  ⟨⟨.express, rfl, Or.inl rfl⟩, fun β h => law_prevails.2.2.2 β (by
    cases β with
    | superior => exact ⟨h.1, id⟩
    | _ => exact h)⟩

/-- Control, the narrow reading: if the 'акти предмета' leave out the Court's own papers prepared for deciding, no document falls under both. -/
theorem no_collision_if_internal_papers_are_outside (s : Request) :
    ¬ Collide { lawNorm with scope := fun s => s.pending = true ∧ s.inFile = true ∧ s.preparedForDeciding = false } rulesNorm s :=
  fun h => Bool.noConfusion (h.1.1.2.2.symm.trans h.2.1.1)

/-- Control: if every document prepared for deciding counted as designated secret, there would be no conflict. -/
theorem no_conflict_if_reports_are_secret :
    ¬ GenuineConflict
      { lawNorm with exceptions := [{ source := lawSource "čl. 11 st. 1, 3 st. 2", holds := fun s => s.preparedForDeciding = true }] }
      rulesNorm :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih2310
