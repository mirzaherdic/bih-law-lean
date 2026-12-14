import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0037: who may be a proxy (čl. 46 st. 1) vs a household member or employee acting without a punomoć (čl. 47 st. 3)

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 ispravka, 50/10, 66/18; čl. 46 st. 1 as replaced by 50/10, čl. 47 st. 3 from 2002; the
amendments applied by hand in `corpus/`, as its `meta.json` says). Rejected candidate, proved here
(MH-268) on both readings the rejection gives.

**Reading A** (the rejection's main reading): čl. 47 st. 3 relaxes only the *proof* of an
authority that exists ('ako nema sumnje u postojanje i obim punomoći'); a punomoć given to a person
čl. 46 st. 1 does not allow as a proxy is not one whose existence is beyond doubt (its regularity is
examined ex officio, čl. 48 st. 3). So st. 3 reaches only persons čl. 46 st. 1 admits, and the two
never collide (`not_genuine`).

**Reading B**: čl. 47 st. 3 is a substantive exception ('Izuzetno') that lets the persons it names
act although čl. 46 st. 1 excludes some of them (a natural person's household member who is not a
relative, a natural person's employee). Then they collide (`collide_B`), but st. 3 is strictly
narrower (named persons, one particular act, the official's leave, no punomoć attached, no doubt
about the authority), in the same act, so *lex specialis* settles it (`settled_B`). The 50/10
wording of čl. 46 st. 1 is not 'later' in Lean's sense: provisions of one consolidated act are never
ordered by *lex posterior* (`docs/method.md`).

Either way no genuine conflict remains; `not_genuine` (reading A) is the theorem the finding names.
-/

namespace BihLaw.Findings.Bih0037

inductive PartyKind where
  | natural
  | legal
  deriving Repr, DecidableEq

/-- The person who would act for the party. -/
inductive Person where
  | attorney
  /-- 'advokatsko društvo' -/
  | lawFirm
  /-- 'zaposleni kod službe za besplatnu pravnu pomoć' -/
  | legalAidStaff
  /-- 'lice koje je u radnom odnosu sa njom': employed by the party. -/
  | employee
  /-- 'bračni, odnosno vanbračni supružnik' (a member of the party's family). -/
  | spouse
  /-- 'srodnik stranke po krvi ili po tazbini' (a member of the party's family). -/
  | relative
  /-- A member of the party's household who is neither spouse nor relative. -/
  | householdMember
  | other
  deriving Repr, DecidableEq

/-- A person seeks to perform an act in the procedure for a party, as the party's proxy. -/
structure Case where
  party : PartyKind
  person : Person
  /-- A punomoć is attached (written, or given orally on the record). -/
  punomocAttached : Bool
  /-- There is no doubt about the existence and extent of the authority ('nema sumnje u
  postojanje i obim punomoći'), as a matter of fact. -/
  noDoubt : Bool
  deriving Repr

/-- čl. 46 st. 1: who may be a proxy. -/
def eligible : PartyKind → Person → Bool
  | _, .attorney => true
  | _, .lawFirm => true
  | _, .legalAidStaff => true
  | .legal, .employee => true
  | .natural, .spouse => true
  | .natural, .relative => true
  | _, _ => false

/-- čl. 47 st. 3: 'član njene porodice ili domaćinstva ili lice koje je u radnom odnosu sa njom'. -/
def named : Person → Bool
  | .employee => true
  | .spouse => true
  | .relative => true
  | .householdMember => true
  | _ => false

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- čl. 46 st. 1: "Punomoćnik može biti advokat, advokatsko društvo ili zaposleni kod službe za
besplatnu pravnu pomoć, za pravna lica zaposleni kod tog pravnog lica, a za fizička lica bračni,
odnosno vanbračni supružnik stranke ili srodnik stranke po krvi ili po tazbini."

Conditions encoded: a person acts as a party's proxy in the procedure (every `Case`). Read as the
closed list it is since 50/10 replaced 'Punomoćnik može biti svako lice'. Compliant: the official
accepts the person (`true`) only if the list names them for this kind of party. -/
def whoMayBeProxy : Norm Case Bool :=
  { source := source "čl. 46 st. 1"
    scope := fun _ => True
    deontic := .duty fun s accepted => accepted = true → eligible s.party s.person = true }

/-- čl. 47 st. 3, the words common to both readings: "Izuzetno, službeno lice koje vodi postupak
ili obavlja pojedine radnje u postupku može dopustiti da u ime stranke, kao njen punomoćnik,
izvrši određenu radnju bez priložene punomoći član njene porodice ili domaćinstva ili lice koje je
u radnom odnosu sa njom, ako nema sumnje u postojanje i obim punomoći."

Conditions: a named person, one act ('određenu radnju', every `Case`), no punomoć attached, no
doubt about the authority. Allowed: the official accepts the person (`true`). -/
def withoutPunomocScope (s : Case) : Prop :=
  named s.person = true ∧ s.punomocAttached = false ∧ s.noDoubt = true

/-- Reading A: 'postojanje … punomoći' is the existence of a punomoć valid under the act, and a
punomoć to a person čl. 46 st. 1 excludes is none (čl. 48 st. 3: "Pravilnost punomoći ispituje se
po službenoj dužnosti"). The scope adds that condition. -/
def withoutPunomocA : Norm Case Bool :=
  { source := source "čl. 47 st. 3"
    scope := fun s => withoutPunomocScope s ∧ eligible s.party s.person = true
    deontic := .permission fun _ accepted => accepted = true }

/-- Reading A: in no situation does st. 3 allow what čl. 46 st. 1 forbids. -/
theorem no_collision (s : Case) : ¬ Collide withoutPunomocA whoMayBeProxy s := by
  intro ⟨ha, _, c, hc, hn⟩
  exact hn fun _ => ha.1.2

theorem not_genuine : ∀ s, ¬ GenuineConflictAt withoutPunomocA whoMayBeProxy s :=
  fun s h => no_collision s h.1

/-- Reading B: st. 3 as a substantive exception, without the validity condition. -/
def withoutPunomocB : Norm Case Bool :=
  { source := source "čl. 47 st. 3"
    scope := withoutPunomocScope
    deontic := .permission fun _ accepted => accepted = true }

/-- Reading B collides with čl. 46 st. 1: a natural person's household member who is not a
relative, with no punomoć attached and no doubt about the authority, may act under st. 3 but is
not on the list of čl. 46 st. 1. -/
theorem collide_B : Collide withoutPunomocB whoMayBeProxy ⟨.natural, .householdMember, false, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, fun h => absurd (h rfl) (by decide)⟩

/-- Reading B: st. 3 is strictly narrower than čl. 46 st. 1 (an attorney falls under the second
only), in the same act, rank and legal order, and no clause says otherwise: *lex specialis*
settles the collision for st. 3. -/
theorem settled_B : Settled withoutPunomocB whoMayBeProxy :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨.natural, .attorney, false, true⟩, trivial, fun h => absurd h.1 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_B : ∀ s, ¬ GenuineConflictAt withoutPunomocB whoMayBeProxy s :=
  fun _ => not_genuine_of_settled (.inl settled_B)

end BihLaw.Findings.Bih0037
