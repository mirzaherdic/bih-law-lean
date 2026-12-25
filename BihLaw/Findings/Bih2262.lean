import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2262: breaking into a protected computer database of personal data: prison up to six months (čl. 186 st. 2) vs a fine or up to three years (čl. 393 st. 2). Rejected: two offences

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1622.

The law: 'Ko neovlašćeno prodre u kompjutorsku bazu osobnih podataka ili te podatke neovlašćeno koristi ili ih učini dostupnim drugoj osobi, kaznit će se zatvorom do šest
mjeseci.' (čl. 186 st. 2). 'Ko unatoč zaštitnim mjerama neovlašćeno pristupi računalnim podacima ili programima ili neovlašćeno presreće njihov prijenos, kaznit će se novčanom
kaznom ili kaznom zatvora do tri godine.' (čl. 393 st. 2).

Modelling choices.
* One offence described twice, or two? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act": two, where each description takes in a harm
  present in the act that the other leaves out. Here each does.
  - Čl. 186 takes in the harm to the persons the data are about. Its other acts, reading another's letter (st. 1) and using the data or passing them on (st. 2), show that it
    punishes the breach of a person's secrecy, whether or not anything was protected. Čl. 393 asks nothing about whose or what data they are.
  - Čl. 393 takes in the harm to the holder of the system, whose protective measures were overcome; its graver form (st. 4) goes by whose system it is and by the damage.
    Čl. 186 asks for no protective measures and nothing about the holder.
  The victims differ: the persons described in the database, and the body that keeps and protects it. The chapters (freedoms and rights of people; systems of electronic data
  processing) agree with that and are not the ground.
* So čl. 54 st. 1 has a sentence determined for each offence within its own band: `not_genuine`.
* Were they one offence, the conditions would cross and the bands collide: `conflict_if_one`. That reading is not taken.
* BIH-2254 (čl. 393 st. 2 and čl. 397 st. 1) differs: both articles there are about the broken protection of one system.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide. Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence.
-/

namespace BihLaw.Findings.Bih2262

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A person without authority gets at computer data. -/
structure Case where
  unauthorised : Bool
  /-- They enter a computer database of personal data (čl. 186 st. 2). -/
  entersPersonalDatabase : Bool
  /-- They reach computer data or programs despite protective measures (čl. 393 st. 2). -/
  reachesDataDespiteProtection : Bool
  /-- They intercept the transmission of computer data (čl. 393 st. 2). -/
  intercepts : Bool
  deriving Repr

/-- Čl. 393 st. 2, quoted above. The court may impose a fine or up to three years. -/
def dataAccess : Norm Case Punishment :=
  { source := kzSource "čl. 393 st. 2"
    scope := fun s => s.unauthorised = true ∧ (s.reachesDataDespiteProtection = true ∨ s.intercepts = true)
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 186 st. 2, quoted above (its first act). The court must stay with prison up to six months. -/
def personalDatabase : Norm Case Punishment :=
  { source := kzSource "čl. 186 st. 2"
    scope := fun s => s.unauthorised = true ∧ s.entersPersonalDatabase = true
    deontic := .duty fun _ p => prisonFromTo 1 6 p }

/-! ## Two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 393 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 393 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := dataAccess.source
    scope := dataAccess.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 186 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := personalDatabase.source
    scope := personalDatabase.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 1 6 f.punishment }

/-- Two offences: each band bounds the sentence for its own, so nothing collides in any case. -/
theorem no_collision (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

/-- So the two bands are no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict firstIfTwo secondIfTwo :=
  fun ⟨s, h, _⟩ => no_collision s h

/-! ## Were they one offence -/

/-- The case of the finding: the password of a clinic's database of patients is cracked. -/
def witness : Case :=
  { unauthorised := true, entersPersonalDatabase := true, reachesDataDespiteProtection := true, intercepts := false }

/-- A database of customers left open without a password: čl. 186 only. -/
def unprotected : Case := { witness with reachesDataDespiteProtection := false }

/-- The protected drawings of a machine: čl. 393 only. -/
def drawings : Case := { witness with entersPersonalDatabase := false }

/-- Not taken: with one sentence for the act, two years are allowed by čl. 393 st. 2 and forbidden by čl. 186 st. 2, and nothing orders the two. -/
theorem conflict_if_one : GenuineConflict dataAccess personalDatabase :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := drawings) ⟨rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := unprotected) ⟨rfl, rfl⟩
        (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2262
