import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0274, cross-check (MH-645)

Second formalization, written without reading `BihLaw.Findings.Bih0274` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-645 and the text in
`corpus/canton-unsko-sanski/zakon-o-obrazovanju-odraslih/` (Službeni glasnik Unsko-sanskog kantona 15/21).

**The texts** (Zakon o obrazovanju odraslih USK, 15/21; no amendment in the corpus).

* čl. 16 st. 1: "Organizator obrazovanja odraslih mogu biti ustanove, organizacije i drugi pravni subjekti, koji
  ispunjavaju uslove za obavljanje ove djelatnosti." The addressee of both penal provisions.
* čl. 32: "Obrazovanje odraslih zasniva se na planovima i programima obrazovanja odraslih ili dijelovima
  odgovarajućih programa za redovne učenike prilagođenim odraslima, …". The general article of chapter IV
  ("PLAN I PROGRAM OBRAZOVANJA ODRASLIH"); čl. 33 (plan), 35 (programme), 39 and 40 (formal programmes),
  41 (non-formal), 42, 43 and 44 (programmes of the chamber, of practical work, of training at employers) regulate
  the plans and programmes it founds education on.
* čl. 65 st. 1: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj organizator obrazovanja
  odraslih koji: … b) ne obavlja djelatnost u skladu s programom obrazovanja (član 32. ovog zakona);". st. 3: "Za
  prekršaje iz stava (1) ovog člana organizatoru obrazovanja odraslih izriče se zaštitna mjera trajne zabrane
  izvođenja programa obrazovanja odraslih i briše se iz Registra obrazovanja odraslih." Mandatory: 'izriče se',
  'briše se'.
* čl. 66 st. 1: "Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj organizator obrazovanja odraslih
  ako: … c) ne obavlja djelatnost u skladu s programom obrazovanja iz članova 32., 33.,35., 39., 40., 41., 42., 43. i
  44. ovog zakona;". st. 3: "Za prekršaje iz stava (1) ovog člana organizatoru obrazovanja odraslih mogu se izreći i
  zaštitne mjere zabrane izvođenja programa obrazovanja u trajanju od jedne do tri godine." Optional: 'mogu se'.

**Reading.** Both points describe the same conduct in the same words, "ne obavlja djelatnost u skladu s programom
obrazovanja", and both cite čl. 32. čl. 66 st. 1 tač. c lists čl. 32 first and then the articles that regulate the
kinds of programme čl. 32 founds adult education on. So both points are given the same conditions: an organiser
that does not run its activity according to its education programme.

**The norms.** čl. 66 (tač. c with st. 1 and 3) is a permission to the court: a fine of 1.000 to 5.000 KM, with or
without a ban of one to three years, and no deletion from the Register. čl. 65 (tač. b with st. 1 and 3) is a duty:
a fine of 2.000 to 10.000 KM, the permanent ban and the deletion. The conduct is the sanction imposed on the
organiser.

**The collision.** For an organiser that runs a programme otherwise than the programme says, čl. 66 allows a fine of
1.000 KM and no protective measure; čl. 65 requires at least 2.000 KM, the permanent ban and the deletion. In fact no
sanction čl. 66 allows meets čl. 65 (`no_sanction_meets_both`): čl. 66 never allows the permanent ban.

**Priority.** One act and legal order: *posterior* cannot apply. With the same conditions neither norm is narrower,
and neither point says it prevails (`unsettled_within_act`).

**The other reading.** If '(član 32. ovog zakona)' in čl. 65 were read as confining tač. b to breaches of čl. 32
alone, while čl. 66 tač. c also reached breaches only čl. 33, 35 or 39–44 write, čl. 65 would be strictly narrower and
*lex specialis* would settle the collision for it (`settled_on_narrow_reading`). That reading is rejected: čl. 32 is
the article on which every programme of chapter IV rests, and it would leave čl. 66's express citation of čl. 32
without a single case: the legislature named the breach of čl. 32 in both points with different sanctions, which is
the defect the claim states, not a general rule and its special exception.

Not modelled: the responsible person's fines (čl. 65 st. 2: 2.000 to 5.000 KM; čl. 66 st. 2: 1.000 to 3.000 KM),
which collide in the same way. Amounts are in KM (whole marks suffice for the bands).
-/

namespace BihLaw.Findings.Bih0274CrossCheck

open BihLaw

/-- An organiser of adult education whose activity is examined in a misdemeanour procedure. -/
structure Situation where
  /-- an organiser of adult education (čl. 16 st. 1) -/
  organiser : Bool
  /-- it does not run its activity according to its education programme (čl. 65 st. 1 tač. b, čl. 66 st. 1 tač. c) -/
  notPerProgramme : Bool
  /-- the programme rule breached is one written only in čl. 33, 35 or 39–44 (used only for the narrow reading) -/
  onlyOtherArticles : Bool
  deriving Repr, DecidableEq

/-- A protective measure banning the organiser from running programmes. -/
inductive Ban where
  | none
  /-- a ban for the given number of years -/
  | temporary (years : Nat)
  | permanent
  deriving Repr, DecidableEq

/-- The sanction the court imposes on the organiser. -/
structure Conduct where
  /-- the fine, in KM -/
  fineKM : Nat
  ban : Ban
  /-- the organiser is deleted from the Register -/
  deleted : Bool
  deriving Repr, DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21", article }

/-- The sanctions čl. 66 st. 1 and 3 allow: "Novčanom kaznom od 1.000 do 5.000 KM", and "mogu se izreći i zaštitne
mjere zabrane izvođenja programa obrazovanja u trajanju od jedne do tri godine". -/
def allowed66 (c : Conduct) : Prop :=
  1000 ≤ c.fineKM ∧ c.fineKM ≤ 5000 ∧
    (c.ban = .none ∨ ∃ y, c.ban = .temporary y ∧ 1 ≤ y ∧ y ≤ 3) ∧ c.deleted = false

/-- The sanction čl. 65 st. 1 and 3 require: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM", "izriče se zaštitna
mjera trajne zabrane izvođenja programa obrazovanja odraslih i briše se iz Registra". -/
def required65 (c : Conduct) : Prop :=
  2000 ≤ c.fineKM ∧ c.fineKM ≤ 10000 ∧ c.ban = .permanent ∧ c.deleted = true

/-- čl. 66 st. 1 tač. c and st. 3. Conditions: an "organizator obrazovanja odraslih" that "ne obavlja djelatnost u
skladu s programom obrazovanja iz članova 32., 33.,35., 39., 40., 41., 42., 43. i 44.". Permission: the sanctions of
`allowed66`. -/
def permit66 : Norm Situation Conduct :=
  { source := zoo "čl. 66 st. 1 tač. c, st. 3"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .permission fun _ c => allowed66 c }

/-- čl. 65 st. 1 tač. b and st. 3. Conditions: an "organizator obrazovanja odraslih" that "ne obavlja djelatnost u
skladu s programom obrazovanja (član 32. ovog zakona)". Duty: the sanction of `required65`. -/
def require65 : Norm Situation Conduct :=
  { source := zoo "čl. 65 st. 1 tač. b, st. 3"
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true
    deontic := .duty fun _ c => required65 c }

/-- The witness: an organiser that runs a programme otherwise than the programme provides. -/
def witness : Situation := { organiser := true, notPerProgramme := true, onlyOtherArticles := false }

/-- A fine of 1.000 KM and no protective measure. -/
def lenient : Conduct := { fineKM := 1000, ban := .none, deleted := false }

theorem collide : Collide permit66 require65 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    lenient, ?_, ?_⟩
  · exact ⟨by decide, by decide, Or.inl rfl, rfl⟩
  · intro ⟨h, _⟩
    exact absurd h (by decide)

/-- No sanction čl. 66 allows meets čl. 65: čl. 66 never allows the permanent ban. -/
theorem no_sanction_meets_both (c : Conduct) : ¬ (allowed66 c ∧ required65 c) := by
  intro ⟨⟨_, _, hb, _⟩, ⟨_, _, hp, _⟩⟩
  rcases hb with hb | ⟨y, hy, _⟩
  · rw [hp] at hb; cases hb
  · rw [hp] at hy; cases hy

/-- In the case of the claim the organiser runs a programme otherwise than the programme provides (čl. 65 st. 1
tač. b and čl. 66 st. 1 tač. c). Both points govern it with the same conditions; čl. 66 lets the court fine it 1.000 KM
and impose no measure, čl. 65 requires at least 2.000 KM, the permanent ban and deletion from the Register. One act,
the same conditions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict permit66 require65 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The narrow reading (rejected above) -/

/-- čl. 65 st. 1 tač. b read as confined to breaches of čl. 32 alone. -/
def require65Narrow : Norm Situation Conduct :=
  { require65 with
    scope := fun s => s.organiser = true ∧ s.notPerProgramme = true ∧ s.onlyOtherArticles = false }

/-- On that reading čl. 65 would be *lex specialis* and the collision settled: the genuineness rests on reading
both points as describing the same breach, as their identical words and čl. 66's citation of čl. 32 say. -/
theorem settled_on_narrow_reading : Settled require65Narrow permit66 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, h.2.1⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ witness with onlyOtherArticles := true }, ⟨rfl, rfl⟩, ?_⟩
  intro ⟨_, _, h⟩
  cases h

end BihLaw.Findings.Bih0274CrossCheck
