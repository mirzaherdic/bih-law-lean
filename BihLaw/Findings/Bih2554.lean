import BihLaw.Defeasible

/-!
# BIH-2554 (rejected): registering a pensioner for health insurance, seven days from the day the decision sets (čl. 6 st. 2) or from its dispatch (čl. 11 st. 2)

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 6 st. 2 (48/16, 20/22): 'Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u
  Jedinstveni sistem … u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje.'
* Čl. 11 st. 2: 'Prijava za zdravstveno osiguranje dostavlja se elektronskim putem … u roku od sedam dana od dana otpreme rješenja o priznavanju
  prava na penziju, odnosno priznavanja prava na isplatu penzije.'
* Čl. 12 st. 2 (unemployed persons) and čl. 13a st. 2 (parent-carers): 'u roku od sedam dana od dana pravosnažnosti rješenja o utvrđivanju prava'.

**Why it is no defect.** Each provision is a duty to file by a last day. Filing by the earlier of the two days honours both (`not_genuine`), whatever
event starts the special time. A time for performing a duty is no permission to use all of it against a shorter one (so BIH-0845, MH-818).

**What is left.** A decision issued more than seven days after the day it sets leaves no day on which čl. 6 st. 2 can be met
(`general_unmeetable_if_issued_late`). That is a defect of čl. 6 st. 2 alone, an impossible duty, and not of the pair (`docs/method/defects.md`: such a
duty is recorded once). The explanation of BIH-2560, the same defect for voluntary insurance, names pensioners too.

Controls: read as a permission to wait, the special time does collide. It is then settled for the special rule if the list of payers in
čl. 6 st. 2 is compared whole (`settled_as_permission`), and genuine if it is taken article by article (`genuine_as_permission_by_article`).
-/

namespace BihLaw.Findings.Bih2554

open BihLaw

/-- The payers čl. 6 st. 2 names, by the article that governs them. -/
inductive Payer where
  /-- čl. 11: the federal pension institute, for pensioners -/
  | pension
  /-- čl. 12: the federal employment institute -/
  | unemployment
  /-- čl. 13a: the centre for social work, for parent-carers -/
  | carer
  /-- čl. 10, 13 and 14 -/
  | other
  deriving DecidableEq

/-- One application for registration. Days are numbered from one common day. -/
structure Case where
  payer : Payer
  /-- the day the decision sets -/
  daySet : Nat
  /-- the day the decision is issued -/
  issued : Nat
  /-- the day it is dispatched -/
  dispatched : Nat
  /-- the day it becomes final -/
  final : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- Čl. 6 st. 2 (quoted above). Conditions encoded: any payer of the articles it names. Conduct: the day of filing. -/
def general : Norm Case Nat :=
  { source := src "čl. 6 st. 2", scope := fun _ => True, deontic := .duty fun s d => d ≤ s.daySet + 7 }

/-- A special provision: one payer, seven days from an event of the decision. -/
def within7 (article : String) (p : Payer) (event : Case → Nat) : Norm Case Nat :=
  { source := src article, scope := fun s => s.payer = p, deontic := .duty fun s d => d ≤ event s + 7 }

/-- Čl. 11 st. 2 (quoted above): the pension institute, from dispatch. -/
def pensioners : Norm Case Nat := within7 "čl. 11 st. 2" .pension (·.dispatched)

/-- Čl. 12 st. 2 (quoted above): the employment institute, from finality. -/
def unemployed : Norm Case Nat := within7 "čl. 12 st. 2" .unemployment (·.final)

/-- Čl. 13a st. 2 (quoted above): the centre for social work, from finality. -/
def carers : Norm Case Nat := within7 "čl. 13a st. 2" .carer (·.final)

/-- Two last days never collide, whatever event starts the second. -/
theorem not_genuine_of_event (article : String) (p : Payer) (event : Case → Nat) :
    ¬ GenuineConflict general (within7 article p event) := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  exact h 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict general pensioners := not_genuine_of_event _ _ _

theorem not_genuine_unemployed : ¬ GenuineConflict general unemployed := not_genuine_of_event _ _ _

theorem not_genuine_carers : ¬ GenuineConflict general carers := not_genuine_of_event _ _ _

/-! ## With the fact that nothing can be filed before the decision exists -/

/-- The same duty, where a filing also needs the decision to have been issued. -/
def onceIssued (n : Norm Case Nat) (f : Case → Nat → Prop) : Norm Case Nat :=
  { n with deontic := .duty fun s d => f s d ∧ s.issued ≤ d }

/-- If the decision is issued within the general seven days and not after the event of the special provision, filing on the day of issue
meets both. -/
theorem no_collision_if_issued_in_time (article : String) (p : Payer) (event : Case → Nat) (s : Case)
    (hg : s.issued ≤ s.daySet + 7) (he : s.issued ≤ event s) :
    ¬ Collide (onceIssued general fun s d => d ≤ s.daySet + 7)
      (onceIssued (within7 article p event) fun s d => d ≤ event s + 7) s :=
  fun h => h.2.2 s.issued ⟨⟨hg, Nat.le_refl _⟩, ⟨Nat.le_trans he (Nat.le_add_right _ _), Nat.le_refl _⟩⟩

/-- If it is issued later, no filing meets the general time at all, with or without the special provision. -/
theorem general_unmeetable_if_issued_late (s : Case) (h : s.daySet + 7 < s.issued) (d : Nat) :
    ¬ (d ≤ s.daySet + 7 ∧ s.issued ≤ d) :=
  fun hd => absurd (Nat.lt_of_lt_of_le h hd.2) (Nat.not_lt_of_le hd.1)

/-! ## The reading not taken: the special time as a permission to wait -/

def asPermission : Norm Case Nat :=
  { pensioners with deontic := .permission fun s d => d ≤ s.dispatched + 7 }

/-- A pension recognised from 1 June by a decision issued on 3 June and dispatched on 4 June. -/
def witness : Case := { payer := .pension, daySet := 1, issued := 3, dispatched := 4, final := 20 }

theorem settled_as_permission : Settled asPermission general :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with payer := .other }, trivial, fun h => Payer.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem genuine_as_permission_by_article :
    GenuineConflict asPermission { general with scope := fun s => s.payer = .pension } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      witness.dispatched + 7, Nat.le_refl _, by decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2554
