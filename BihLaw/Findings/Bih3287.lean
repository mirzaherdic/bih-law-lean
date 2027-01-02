import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3287: approval of a private practice while the applicant is still employed: a notice that the employment will end is enough (FBiH private practice rulebook 104/13 čl. 58 st. 2 tač. 11, čl. 61 st. 1) vs the ruling finds that the conditions are met, 'da nije u radnom odnosu' among them (FBiH Zakon o zdravstvenoj zaštiti čl. 162 st. 1 tač. 6, čl. 165 st. 1)

Formalized in MH-3121.

Rulebook (Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26):
* čl. 58 st. 2: 'Uz zahtjev iz stava (1) ovog člana se prilaže slijedeća dokumentacija: … 11) dokaz da nije u radnom odnosu,
  odnosno da ne obavlja drugu samostalnu djelatnost, odnosno dokaz o najavi prekida radnog odnosa'.
* čl. 61 st. 1: 'Na osnovu podnijetog dokumentiranog zahtjeva iz čl. 58. i 59. … Ministarstvo donosi rješenje kojim se utvrđuje
  ispunjenost uvjeta prostora, opreme i kadra za obavljanje privatne prakse … ili donosi rješenje kojim se zahtjev odbija kao
  neosnovan.' The staff conditions are those of čl. 162 of the law (čl. 54 st. 1).
* čl. 65: pharmacies and surgeries with haemodialysis have rulebooks of their own.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13):
* čl. 162 st. 1: 'Privatnu praksu može samostalno obavljati zdravstveni radnik … pod sljedećim uslovima: … 6) da nije u radnom
  odnosu, odnosno da ne obavlja drugu samostalnu djelatnost'; čl. 164 st. 2 asks the same of the other workers.
* čl. 165 st. 1: 'Zahtjev … podnosi se nadležnom kantonalnom ministru koji rješenjem utvrđuje ispunjenost uslova za obavljanje
  privatne prakse iz čl. 162. i 164. ovog zakona.'
* čl. 166: the worker 'ne može početi da radi u privatnoj praksi, dok nadležni kantonalni ministar rješenjem ne utvrdi da su
  ispunjeni uslovi za početak rada'.

**When the law's condition must be met (`Moment`).** Taken: on the day of the ruling. Čl. 165 has the ruling find 'ispunjenost'
of the conditions, and čl. 166 makes that finding the gate before work starts, so a condition not yet met cannot be found met. No
article provides for a conditional ruling or a later check. Against it: čl. 162 speaks of who may carry on the practice
('obavljati'). If it is enough that the employment has ended when work starts, nothing collides (`no_collision_at_start`).

**What the notice does (`NoticeUse`).** Taken: it replaces the proof that the applicant is not employed, as a third alternative of
one item, and the ruling is given on the documented request. If it only opens the procedure and the ministry must wait for the
end of the employment, nothing collides either (`no_collision_if_only_opening`).

Priority: a law and a rulebook issued under it (čl. 165 st. 2), one legal order. No clause orders them; *lex superior* names the
law as the norm to apply and does not settle.
-/

namespace BihLaw.Findings.Bih3287

open BihLaw

/-- An application for a private practice on the day the ministry rules on it. -/
structure Application where
  /-- A pharmacy or a surgery with haemodialysis (rulebook čl. 65). -/
  otherRulebook : Bool
  /-- The other conditions of čl. 162 and 164 are met, and the other documents of čl. 58 enclosed. -/
  otherConditions : Bool
  /-- 'u radnom odnosu' on that day -/
  employed : Bool
  /-- 'obavlja drugu samostalnu djelatnost' on that day -/
  otherActivity : Bool
  /-- 'dokaz o najavi prekida radnog odnosa' is enclosed. -/
  noticeEnclosed : Bool
  /-- The employment will have ended by the day work in the practice starts. -/
  endsBeforeStart : Bool
  deriving DecidableEq, Repr

/-- What the ministry does on that day. -/
inductive Act where
  /-- A ruling that finds the conditions met. -/
  | approve
  /-- No ruling yet. -/
  | wait
  /-- A ruling that refuses the request. -/
  | refuse
  deriving DecidableEq, Repr

/-- When the condition 'da nije u radnom odnosu' must be met. -/
inductive Moment where
  | atRuling
  | atStart
  deriving DecidableEq, Repr

/-- What the enclosed notice is enough for. -/
inductive NoticeUse where
  | forRuling
  | onlyOpening
  deriving DecidableEq, Repr

/-- Rulebook čl. 58 st. 2 tač. 11 with čl. 61 st. 1 (quoted above).

Conditions encoded: not one of the practices of čl. 65; the other conditions and documents; no other independent activity; and
either no employment or the notice. Allows the ruling that finds the conditions met; on `.onlyOpening` only for an applicant who
is no longer employed. -/
def rulebook (u : NoticeUse) : Norm Application Act :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
        gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26",
        article := "čl. 58 st. 2 tač. 11, čl. 61 st. 1" }
    enacted := 20140107
    scope := fun a => a.otherRulebook = false ∧ a.otherConditions = true ∧ a.otherActivity = false ∧
      (a.employed = false ∨ a.noticeEnclosed = true)
    deontic := .permission fun a c => c = .approve ∧ (u = .forRuling ∨ a.employed = false) }

/-- The condition of čl. 162 st. 1 tač. 6, judged at the moment `m`. -/
def notEmployed (m : Moment) (a : Application) : Prop :=
  a.otherActivity = false ∧ (a.employed = false ∨ (m = .atStart ∧ a.endsBeforeStart = true))

/-- Law čl. 165 st. 1 with čl. 162 st. 1 tač. 6 and čl. 164 st. 2 (quoted above).

Conditions encoded: every application for a private practice. Compliant: a ruling that finds the conditions met only where they
are met; waiting and refusing do not breach this article. -/
def law (m : Moment) : Norm Application Act :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13",
        article := "čl. 162 st. 1 tač. 6, čl. 165 st. 1" }
    enacted := 20100810
    scope := fun _ => True
    deontic := .duty fun a c => c = .approve → a.otherConditions = true ∧ notEmployed m a }

/-- Witness: a doctor still employed by a hospital, who meets every other condition and encloses the notice. -/
def witness : Application :=
  { otherRulebook := false, otherConditions := true, employed := true, otherActivity := false,
    noticeEnclosed := true, endsBeforeStart := true }

/-- A doctor employed by a hospital applies for a private practice with every document and a notice that the employment ends next
month. The rulebook lets the ministry give the ruling now; the law has the ruling find that the doctor is not employed, which is
untrue on that day. A bylaw against its law, with no clause between them: genuine. -/
theorem conflict : GenuineConflict (rulebook .forRuling) (law .atRuling) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, .approve, ⟨rfl, Or.inl rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases (h rfl).2.2 with h | ⟨h, _⟩ <;> cases h

/-- Control: if the condition is judged when work starts, an applicant whose employment ends by then collides with nothing. -/
theorem no_collision_at_start (u : NoticeUse) (a : Application) (h : a.endsBeforeStart = true) :
    ¬ Collide (rulebook u) (law .atStart) a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨hr.1.2.1, hr.1.2.2.1, Or.inr ⟨rfl, h⟩⟩

/-- Control: if the notice only opens the procedure, nothing collides. -/
theorem no_collision_if_only_opening (m : Moment) (a : Application) :
    ¬ Collide (rulebook .onlyOpening) (law m) a := by
  rintro ⟨hr, _, _, ⟨_, hu⟩, hn⟩
  rcases hu with hu | hu
  · cases hu
  · exact hn fun _ => ⟨hr.1.2.1, hr.1.2.2.1, Or.inl hu⟩

/-- Control: for an applicant who is not employed on the day of the ruling nothing collides. -/
theorem no_collision_not_employed (u : NoticeUse) (m : Moment) (a : Application) (h : a.employed = false) :
    ¬ Collide (rulebook u) (law m) a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨hr.1.2.1, hr.1.2.2.1, Or.inl h⟩

end BihLaw.Findings.Bih3287
