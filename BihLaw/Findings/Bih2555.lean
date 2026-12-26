import BihLaw.Defeasible

/-!
# BIH-2555 (rejected): deregistering a pensioner from health insurance, seven days from the end of the ground (čl. 19 st. 1) or from dispatch of the decision (čl. 22 st. 3)

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 19 st. 1 (48/16, 20/22, 77/23): 'a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni
  obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika.'
* Čl. 22 st. 3: 'Odjava osiguranja dostavlja se u roku sedam dana od dana otpreme rješenja o prestanku prava na mirovinu, odnosno prestanku prava na
  isplatu penzije.'
* Čl. 24 st. 1 and 2 (benefit recipients; pupils and students): 'u roku od sedam dana od dana donošenja rješenja'. St. 3 (parent-carers): 'u roku od
  sedam dana od dana pravosnažnosti rješenja o prestanku prava na naknadu'.

**Why it is no defect.** Each provision is a duty to file by a last day. Filing by the earlier of the two days honours both (`not_genuine`), whatever
event starts the special time. A time for performing a duty is no permission to use all of it against a shorter one (so BIH-0845, MH-818).

**What is left.** A decision issued more than seven days after the ground ended leaves no day on which čl. 19 st. 1 can be met
(`general_unmeetable_if_issued_late`). That is a defect of čl. 19 st. 1 alone, an impossible duty, and not of the pair (`docs/method/defects.md`: such a
duty is recorded once). The explanation of BIH-2561, the same defect for voluntary insurance, names pensions too. Whether the rulebook may count from the decision at all, against čl. 14 st. 2 of the law, is BIH-2563.

Controls: read as a permission to wait, the special time does collide. It is then settled for the special rule if the list of payers in
čl. 19 st. 1 is compared whole (`settled_as_permission`), and genuine if it is taken article by article (`genuine_as_permission_by_article`).
-/

namespace BihLaw.Findings.Bih2555

open BihLaw

/-- The payers čl. 19 st. 1 names, by the article that governs them. -/
inductive Payer where
  /-- čl. 11: the federal pension institute, for pensioners -/
  | pension
  /-- čl. 13 st. 1: the body for social protection, for benefit recipients -/
  | benefit
  /-- čl. 13 st. 2: the body for education, for pupils and students -/
  | education
  /-- čl. 13a: the centre for social work, for parent-carers -/
  | carer
  /-- čl. 9a, 10, 12 and 14 -/
  | other
  deriving DecidableEq

/-- One deregistration. Days are numbered from one common day. -/
structure Case where
  payer : Payer
  /-- the day the ground of insurance ended -/
  ended : Nat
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

/-- Čl. 19 st. 1, second half (quoted above). Conditions encoded: any payer of the articles it names. Conduct: the day of filing. -/
def general : Norm Case Nat :=
  { source := src "čl. 19 st. 1", scope := fun _ => True, deontic := .duty fun s d => d ≤ s.ended + 7 }

/-- A special provision: one payer, seven days from an event of the decision. -/
def within7 (article : String) (p : Payer) (event : Case → Nat) : Norm Case Nat :=
  { source := src article, scope := fun s => s.payer = p, deontic := .duty fun s d => d ≤ event s + 7 }

/-- Čl. 22 st. 3 (quoted above): the pension institute, from dispatch. -/
def pensioners : Norm Case Nat := within7 "čl. 22 st. 3" .pension (·.dispatched)

/-- Čl. 24 st. 1 (quoted above): from the issue of the decision. -/
def benefits : Norm Case Nat := within7 "čl. 24 st. 1" .benefit (·.issued)

/-- Čl. 24 st. 2 (quoted above): from the issue of the decision. -/
def pupils : Norm Case Nat := within7 "čl. 24 st. 2" .education (·.issued)

/-- Čl. 24 st. 3 (quoted above): from finality. -/
def carers : Norm Case Nat := within7 "čl. 24 st. 3" .carer (·.final)

/-- Two last days never collide, whatever event starts the second. -/
theorem not_genuine_of_event (article : String) (p : Payer) (event : Case → Nat) :
    ¬ GenuineConflict general (within7 article p event) := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  exact h 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict general pensioners := not_genuine_of_event _ _ _

theorem not_genuine_benefits : ¬ GenuineConflict general benefits := not_genuine_of_event _ _ _

theorem not_genuine_pupils : ¬ GenuineConflict general pupils := not_genuine_of_event _ _ _

theorem not_genuine_carers : ¬ GenuineConflict general carers := not_genuine_of_event _ _ _

/-! ## With the fact that nothing can be filed before the decision exists -/

/-- The same duty, where a filing also needs the decision to have been issued. -/
def onceIssued (n : Norm Case Nat) (f : Case → Nat → Prop) : Norm Case Nat :=
  { n with deontic := .duty fun s d => f s d ∧ s.issued ≤ d }

/-- If the decision is issued within the general seven days and not after the event of the special provision, filing on the day of issue
meets both. -/
theorem no_collision_if_issued_in_time (article : String) (p : Payer) (event : Case → Nat) (s : Case)
    (hg : s.issued ≤ s.ended + 7) (he : s.issued ≤ event s) :
    ¬ Collide (onceIssued general fun s d => d ≤ s.ended + 7)
      (onceIssued (within7 article p event) fun s d => d ≤ event s + 7) s :=
  fun h => h.2.2 s.issued ⟨⟨hg, Nat.le_refl _⟩, ⟨Nat.le_trans he (Nat.le_add_right _ _), Nat.le_refl _⟩⟩

/-- If it is issued later, no filing meets the general time at all, with or without the special provision. -/
theorem general_unmeetable_if_issued_late (s : Case) (h : s.ended + 7 < s.issued) (d : Nat) :
    ¬ (d ≤ s.ended + 7 ∧ s.issued ≤ d) :=
  fun hd => absurd (Nat.lt_of_lt_of_le h hd.2) (Nat.not_lt_of_le hd.1)

/-! ## The reading not taken: the special time as a permission to wait -/

def asPermission : Norm Case Nat :=
  { pensioners with deontic := .permission fun s d => d ≤ s.dispatched + 7 }

/-- A survivor's pension whose conditions cease on 1 June; the decision is issued on 4 June and dispatched on 5 June. -/
def witness : Case := { payer := .pension, ended := 1, issued := 4, dispatched := 5, final := 20 }

theorem settled_as_permission : Settled asPermission general :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with payer := .other }, trivial, fun h => Payer.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem genuine_as_permission_by_article :
    GenuineConflict asPermission { general with scope := fun s => s.payer = .pension } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      witness.dispatched + 7, Nat.le_refl _, by decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2555
