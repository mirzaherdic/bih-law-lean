import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3659: breaking the protection of a computer system and reaching its data: a fine or up to three years (čl. 387 st. 2) vs a fine or up to one year (čl. 391 st. 1)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2654; the FBiH twin is BIH-2254, whose articles have the same words, and the shape of the proof is taken from there.

The law: 'Ko unatoč zaštitnim mjerama neovlašteno pristupi računarskim podacima ili programima ili neovlašteno presreće njihov prenos, kaznit će se novčanom kaznom ili kaznom
zatvora do tri godine.' (čl. 387 st. 2). 'Ko se neovlašteno uključi u sistem ili mrežu elektroničke obrade podataka kršenjem mjera zaštite, kaznit će se novčanom kaznom ili
kaznom zatvora do jedne godine.' (čl. 391 st. 1).

Modelling choices.
* 'Unatoč zaštitnim mjerama' and 'kršenjem mjera zaštite' are read as the same fact: the protection is overcome.
* The conditions cross. Who joins a protected network and opens nothing has met čl. 391 and reached no data (`joinOnly`); who breaks the encryption of a disk found in a bag
  has reached data and entered no system (`looseDisk`). Neither case needs an interception, so they cross also when only the alternative of access is compared.
* If every entry into a system were access to its data or programs, since a system always runs programs, čl. 391 st. 1 would be the narrower rule and prevail with its
  milder band: `settled_if_entry_is_access`. Not taken: čl. 391 st. 1 asks only that one connects ('uključi u'), also to a network, and its st. 2 treats data obtained as something
  that may or may not come of it.
* One offence described twice, or two? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the same person overcomes
  the same protection of the same system in one act, and the harm is the broken security of its data. Čl. 391 st. 2 ('podatak dobijen na način iz stava 1 ovoga
  člana') itself calls the entry of st. 1 a way of obtaining data; čl. 387 st. 2 names the protection. No victim or interest is named by one alone. Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Entry as a mere stage of the access, which čl. 387 st. 2 would absorb, is a third reading; neither article has words for it, so it stays a doubt in the finding.
* Left out of the situation: the data of a public body or a company of special public interest and substantial damage (čl. 387, the paragraph printed '(3)'), stopping or disturbing the
  system (čl. 387, the paragraph without a number after st. 2; čl. 390), and use of the data (čl. 391 st. 2, 3).
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose
  within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison has the general minimum of 30 days (čl. 43 st. 1),
  written as one month; terms counted in days are not modelled.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence.
-/

namespace BihLaw.Findings.Bih3659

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
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A person meddles with protected electronic data processing; no public body's data, no substantial damage. -/
structure Case where
  /-- Without authority ('neovlašteno', both articles). -/
  unauthorised : Bool
  /-- Protective measures are overcome ('unatoč zaštitnim mjerama', 'kršenjem mjera zaštite'). -/
  overcomesProtection : Bool
  /-- The offender connects to a system or network of electronic data processing (čl. 391 st. 1). -/
  entersSystemOrNetwork : Bool
  /-- The offender reaches computer data or programs (čl. 387 st. 2). -/
  reachesDataOrPrograms : Bool
  /-- The offender intercepts their transmission (čl. 387 st. 2). -/
  intercepts : Bool
  deriving Repr

/-- Čl. 387 st. 2, quoted above. The court may impose a fine or up to three years. -/
def dataAccess : Norm Case Punishment :=
  { source := kzSource "čl. 387 st. 2"
    scope := fun s => s.unauthorised = true ∧ ((s.overcomesProtection = true ∧ s.reachesDataOrPrograms = true) ∨ s.intercepts = true)
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 391 st. 1, quoted above. The court must stay with a fine or up to one year. -/
def systemEntry : Norm Case Punishment :=
  { source := kzSource "čl. 391 st. 1"
    scope := fun s => s.unauthorised = true ∧ s.entersSystemOrNetwork = true ∧ s.overcomesProtection = true
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a cracked password opens a firm's server and the files on it. -/
def witness : Case :=
  { unauthorised := true, overcomesProtection := true, entersSystemOrNetwork := true, reachesDataOrPrograms := true, intercepts := false }

/-- A protected network is joined and nothing on it opened: čl. 391 only. -/
def joinOnly : Case := { witness with reachesDataOrPrograms := false }

/-- The encryption of a loose disk is broken: čl. 387 only. -/
def looseDisk : Case := { witness with entersSystemOrNetwork := false }

theorem collide : Collide dataAccess systemEntry witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific dataAccess systemEntry ∧ ¬ MoreSpecific systemEntry dataAccess :=
  ⟨not_moreSpecific_of (t := looseDisk) ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := joinOnly) ⟨rfl, rfl, rfl⟩
      (fun h => h.2.elim (fun h => Bool.noConfusion h.2) (fun h => Bool.noConfusion h))⟩

/-- The witness in words: a person without authority cracks the password of a firm's server, connects to it and opens the files stored there. They reached computer data despite
protective measures (čl. 387 st. 2) and connected to a system by breaking its protection (čl. 391 st. 1). Two years are allowed by the first and above the ceiling of the
second. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict dataAccess systemEntry :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## If every entry were access -/

/-- Čl. 391 st. 1 if whoever enters a system thereby reaches its programs. -/
def systemEntryAsAccess : Norm Case Punishment :=
  { systemEntry with scope := fun s => systemEntry.scope s ∧ s.reachesDataOrPrograms = true }

/-- Not taken: on that reading čl. 391 st. 1 is strictly narrower and prevails. -/
theorem settled_if_entry_is_access : Settled systemEntryAsAccess dataAccess :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, Or.inl ⟨h.1.2.2, h.2⟩⟩,
      looseDisk, ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 387 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 387 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := dataAccess.source
    scope := dataAccess.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 391 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := systemEntry.source
    scope := systemEntry.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3659
