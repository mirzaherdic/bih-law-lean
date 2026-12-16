import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0103 (rejected): business policy of a bank: the supervisory board proposes it and submits it to the general meeting for final adoption (ZoB čl. 55 tač. d, čl. 45 st. 1 tač. s, st. 3) vs the supervisory board adopts it (Odluka o sistemu internog upravljanja čl. 71 st. 1)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the text in `corpus/` has the amendments
applied) and the FBiH banking agency's Odluka o sistemu internog upravljanja u banci (Službene novine Federacije
BiH 39/21, 35/25). Examined in MH-332.

The law: the supervisory board 'utvrđuje prijedlog poslovne politike i strategiju banke i plan poslovanja i
podnosi skupštini banke na konačno usvajanje' (čl. 55 tač. d); the general meeting decides 'drugim pitanjima
bitnim za poslovanje banke, koja su u nadležnosti skupštine u skladu sa zakonom' (čl. 45 st. 1 tač. s) and
'ne može nadležnosti iz stava (1) ovog člana prenijeti na drugi organ banke' (st. 3). The decision, in an
article headed 'Usvajanje poslovne politike banke': 'Nadzorni odbor banke donosi poslovnu politiku banke,
prethodno procjenjujući da li ista omogućava provođenje poslovne strategije banke' (čl. 71 st. 1), followed
by what the board weighs in that assessment (st. 2). The decision sets 'minimalni zahtjevi' (čl. 1 st. 1) and
leaves matters other regulations govern to them: 'Na pitanja vezana za sistem internog upravljanja u bankama
…, koja nisu regulisana ovom odlukom, a regulisana su drugim propisima, primjenjivat će se odredbe tih
propisa' (čl. 1 st. 5).

Why rejected. The candidate reads 'donosi' as final adoption by the board, so that a policy the board adopts
without the general meeting is in force (`literal_collides`, `literal_genuine` record that reading). The
decision says nothing of the general meeting: it requires the board to adopt the policy after assessing it
against the strategy, and it neither says the board's act is final nor excludes the submission the law
requires; the submission and the meeting's final adoption are left to the law (čl. 1 st. 5). A board that
adopts the policy after the assessment and submits it to the general meeting, which adopts it, honours both
texts in every situation (`compatible`). The wording differs ('donosi' against 'utvrđuje prijedlog'); the
norms do not collide.

Modelling choices.
* Situation: a bank with its seat in the FBiH licensed by the Agency (decision čl. 1 st. 2; the law), fixing
  its business policy. Nothing else varies.
* Conduct: whether the board assesses the policy against the strategy, whether it adopts (fixes) the policy,
  whether it submits it to the general meeting, and whether the meeting adopts it.
-/

namespace BihLaw.Findings.Bih0103

/-- A bank with its seat in the FBiH, licensed by the Agency, fixing its business policy. -/
abbrev Case := Unit

/-- What the bank's organs do with the business policy. -/
structure Conduct where
  /-- The board assesses whether the policy allows the strategy to be carried out (decision čl. 71 st. 1). -/
  boardAssesses : Bool
  /-- The board adopts the policy (decision: 'donosi'; law: 'utvrđuje prijedlog'). -/
  boardAdopts : Bool
  /-- The board submits it to the general meeting (law čl. 55 tač. d). -/
  submitted : Bool
  /-- The general meeting adopts it (law čl. 55 tač. d, 'konačno usvajanje'). -/
  meetingAdopts : Bool
  deriving Repr

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o sistemu internog upravljanja u banci",
    gazette := "Službene novine Federacije BiH 39/21, 35/25", article }

/-- ZoB čl. 55 tač. d, with čl. 45 st. 1 tač. s, st. 3: the board "utvrđuje prijedlog poslovne politike …
i podnosi skupštini banke na konačno usvajanje"; the meeting may not transfer its competence.

Conditions encoded: a bank (the type). Compliant: the board fixes the proposal and submits it, and the
general meeting adopts it. -/
def lawDuty : Norm Case Conduct :=
  { source := zobSource "čl. 55 tač. d"
    scope := fun _ => True
    deontic := .duty fun _ c => c.boardAdopts = true ∧ c.submitted = true ∧ c.meetingAdopts = true }

/-- Decision čl. 71 st. 1: "Nadzorni odbor banke donosi poslovnu politiku banke, prethodno procjenjujući da li
ista omogućava provođenje poslovne strategije banke." (the reading adopted)

Conditions encoded: a bank of čl. 1 st. 2 (the type). Compliant: the board assesses and adopts the policy. -/
def decisionDuty : Norm Case Conduct :=
  { source := odlukaSource "čl. 71 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.boardAssesses = true ∧ c.boardAdopts = true }

/-- Decision čl. 71 st. 1 read as final adoption by the board (the candidate's reading): the board may put
the policy in force, assessed and adopted, without the general meeting. -/
def literalPermission : Norm Case Conduct :=
  { source := odlukaSource "čl. 71 st. 1"
    scope := fun _ => True
    deontic := .permission fun _ c =>
      c.boardAssesses = true ∧ c.boardAdopts = true ∧ c.meetingAdopts = false }

/-- The board's adoption alone. -/
def boardOnly : Conduct :=
  { boardAssesses := true, boardAdopts := true, submitted := false, meetingAdopts := false }

theorem literal_collides : Collide literalPermission lawDuty () :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    ⟨boardOnly, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩⟩

/-- On that reading the collision would be genuine: a bylaw against its law, neither yielding. -/
theorem literal_genuine : GenuineConflict literalPermission lawDuty :=
  ⟨(), literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why rejected: the board assesses and adopts the policy and submits it to the general meeting, which adopts
it: both texts are honoured, in every situation. -/
theorem compatible (s : Case) : ¬ Collide lawDuty decisionDuty s :=
  fun ⟨_, _, h⟩ => h ⟨true, true, true, true⟩ ⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih0103
