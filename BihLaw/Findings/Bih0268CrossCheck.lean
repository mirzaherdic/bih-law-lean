import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0268, cross-check (MH-624)

Second formalization, written without reading `BihLaw.Findings.Bih0268` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/zakon-o-osnovnom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona
19/23 with 20/24 and 5/26 applied by hand; `meta.json`). Neither amending law changed čl. 138 st. 2 or čl. 164
(20/24 changed čl. 138 st. 1 only).

**The law.** Zakon o osnovnom odgoju i obrazovanju (USK 19/23, 20/24, 5/26):

* čl. 138 st. 2: "Direktora javne osnovne škole imenuje i razrješava školski odbor, uz saglasnost ministra i
  provedene procedure utvrđene pravilnikom kojeg donosi ministar." ("ministar" is defined in čl. 11 st. 4 as
  the minister of the Ministarstvo obrazovanja, nauke, kulture i sporta.)
* čl. 139 st. 2: the board advertises the competition "na način i postupak u skladu sa pravilnikom iz člana
  138. ovog Zakona" — the rulebook of čl. 138 st. 2 fixes the manner and procedure of the selection.
* čl. 164 st. 1 tač. b (transitional and final provisions): "Vlada će na prijedlog Ministarstva, u roku od 6
  mjeseci od dana stupanja na snagu ovog Zakona donijeti: … b) Pravilnik o kriterijima i načinu izbora
  direktora." ("Vlada" is defined in čl. 36 st. 3 as the Government of the canton, "Ministarstvo" in čl. 7 st. 4.)
* čl. 165 st. 1: "Ministar će u roku od šest mjeseci donijeti sve propise iz svoje nadležnosti utvrđene
  Zakonom." (the minister's own period; not needed for the collision).
* čl. 170: in force on the eighth day after publication; all provisions are of one act.

**The collision.** The act to be adopted: the rulebook on how directors of public primary schools are selected
and appointed. čl. 138 st. 2 has the minister adopt it; čl. 164 st. 1 tač. b has the Government adopt it, on the
Ministry's proposal, within six months. One act is adopted by one body, so no adoption honours both
(`conflict`).

**Readings.**

* "pravilnikom kojeg donosi ministar" / "Vlada će … donijeti" are rules on who adopts the act (only that body
  lawfully adopts it), as for BIH-0266 and BIH-0267 of the same canton's education laws.
* *One act.* The law calls for one rulebook on the selection of directors: čl. 138 st. 2's, to which čl. 139
  st. 2 refers for the competition's "način i postupak". čl. 164 st. 1 tač. b cites no article (tač. a cites čl.
  37 and 38), but its "načinu izbora direktora" is that manner of selection, and its "kriterijima" what such a
  rulebook holds (čl. 138 st. 1 requires "mjerljive pokazatelje" of the candidate's work, which the law does not
  define further). No other provision of the law calls for a rulebook on directors. Read as two acts — a
  minister's rulebook on the appointment procedure and a separate Government rulebook on criteria only — the
  norms would govern different acts and not collide (`no_collision_two_acts`); that reading would leave "načinu
  izbora" in tač. b with nothing of its own, since čl. 139 st. 2 gives the manner to čl. 138's rulebook.
* *Public schools.* čl. 164 st. 1 tač. b says "direktora" without "javne". The selection procedure the law
  regulates (competition, the minister's consent, čl. 139–140) is that of public schools; a private school's
  director is appointed by its board with the founder's consent (čl. 138 st. 4, čl. 141) and no rulebook is
  named for it. So both norms are read as governing the rulebook for directors of public primary schools, and
  neither is narrower on that ground.
* *Transitional specialis.* A competing reading takes tač. b as *lex specialis* for the first adoption within six
  months, leaving later rulebooks to the minister. Modelled as `govTransitional` and settled by specialis
  (`settled_transitional`), so a reader can check what the finding rests on. Not taken: čl. 164 is the list of
  acts the Government is to adopt (čl. 165 lists the minister's apart), with no word departing from čl. 138; and
  it would leave the minister to amend an act of the Government.
* "na prijedlog Ministarstva", "u roku od 6 mjeseci" are part of the Government norm's compliance; the clash
  rests on the adopter alone.

**Priority.** One act, so *posterior* does not apply; no clause says which prevails; the conditions are the same
(the six months are a deadline, not a class of acts): genuine (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih0268CrossCheck

open BihLaw

/-- A body that may adopt a cantonal act. -/
inductive Body where
  | minister
  | government
  | other
  deriving Repr, DecidableEq

/-- What an act to be adopted under the law regulates. -/
inductive Subject where
  /-- the selection and appointment of directors of public primary schools: manner, procedure, criteria -/
  | directorSelection
  /-- (for the two-acts reading only) criteria for selecting directors, apart from the procedure -/
  | directorCriteriaOnly
  | other
  deriving Repr, DecidableEq

/-- An act to be adopted under the law. -/
structure Situation where
  subject : Subject
  /-- (for the transitional reading only) the adoption falls within six months of the law's entry into force -/
  withinSixMonths : Bool
  deriving Repr, DecidableEq

/-- How the act is adopted. -/
structure Conduct where
  adopter : Body
  /-- on the Ministry's proposal (čl. 164 st. 1) -/
  ministryProposal : Bool
  /-- within six months of the law's entry into force (čl. 164 st. 1) -/
  inTime : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

/-- čl. 138 st. 2: "Direktora javne osnovne škole imenuje i razrješava školski odbor, uz saglasnost ministra i
provedene procedure utvrđene pravilnikom kojeg donosi ministar." Condition: the act is the rulebook on selecting
and appointing directors of public primary schools. Duty: the minister adopts it. -/
def byMinister : Norm Situation Conduct :=
  { source := src "čl. 138 st. 2",
    scope := fun s => s.subject = .directorSelection,
    deontic := .duty fun _ c => c.adopter = .minister }

/-- čl. 164 st. 1 tač. b: "Vlada će na prijedlog Ministarstva, u roku od 6 mjeseci od dana stupanja na snagu
ovog Zakona donijeti: … b) Pravilnik o kriterijima i načinu izbora direktora." Condition: the act is that
rulebook (one act with čl. 138 st. 2's, module doc). Duty: the Government adopts it on the Ministry's proposal
within six months. -/
def byGovernment : Norm Situation Conduct :=
  { source := src "čl. 164 st. 1 tač. b",
    scope := fun s => s.subject = .directorSelection,
    deontic := .duty fun _ c =>
      c.adopter = .government ∧ c.ministryProposal = true ∧ c.inTime = true }

/-- The transitional reading (not taken): tač. b governs only an adoption within the first six months. -/
def govTransitional : Norm Situation Conduct :=
  { byGovernment with scope := fun s => s.subject = .directorSelection ∧ s.withinSixMonths = true }

/-- The two-acts reading (not taken): tač. b governs a separate rulebook on criteria only. -/
def govCriteriaOnly : Norm Situation Conduct :=
  { byGovernment with scope := fun s => s.subject = .directorCriteriaOnly }

/-- The witness: the adoption of the rulebook on selecting directors of public primary schools, within six
months of the law's entry into force. -/
def witness : Situation := { subject := .directorSelection, withinSixMonths := true }

theorem collide : Collide byMinister byGovernment witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨rfl, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2, _⟩
  rw [h1] at h2
  cases h2

theorem unsettled : ¬ Settled byMinister byGovernment ∧ ¬ Settled byGovernment byMinister :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The adoption of the rulebook on selecting directors of public primary schools: čl. 138 st. 2 has the
minister adopt it, čl. 164 st. 1 tač. b the Government on the Ministry's proposal within six months. No adoption
is both; one act, the same conditions, no priority clause: genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- The transitional reading: confined to the first six months, tač. b is strictly narrower than čl. 138 st. 2
and settled over it by *specialis* (no genuine conflict). The finding rests on rejecting it (module doc). -/
theorem settled_transitional : Settled govTransitional byMinister :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨{ subject := .directorSelection, withinSixMonths := false }, rfl, fun h => by cases h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two-acts reading: a Government rulebook on criteria only and the minister's rulebook on the procedure
govern different acts and never collide. -/
theorem no_collision_two_acts (s : Situation) : ¬ Collide byMinister govCriteriaOnly s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.subject = .directorSelection := ha.1
  have h2 : s.subject = .directorCriteriaOnly := hb.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih0268CrossCheck
