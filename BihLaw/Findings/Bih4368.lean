import BihLaw.Findings.Bih4367

/-!
# BIH-4368: services of social work for a recipient of the permanent allowance in Srednjobosanski kanton

FZ and SBK are the two laws of `BihLaw/Findings/Bih4367.lean`.

* FZ čl. 46 st. 1: 'Pravo na usluge socijalnog i drugog rada mogu osvariti pojedinci, porodice i društvene grupe, neovisno od materijalnih mogućnosti i
  korištenja nekog od oblika socijalne zaštite, radi zaštite njihovih prava i interesa i sprečavanja pojava i ublažavanja posljedica socijalnih problema.'
* SBK čl. 26 st. 3: 'Korisnik stalne novčane pomoći ne može biti i korisnik nekog drugog oblika socijalne zaštite prema ovom zakonu, osim prava na tuđu
  njegu i pomoć ili kućnu njegu i pomoć u kući ako živi sam i nema primanja ni prema jednom drugom osnovu.'
* SBK čl. 23: 'Prava iz socijalne zaštite … su: 1. novčana i druga materijalna pomoć … 5. kućna njega i pomoć u kući 6. usluge socijalnog rada i drugog
  stručnog rada 7. drugi oblici usluga socijalnog rada'.
* SBK čl. 56 st. 1: 'Pravo na usluge socijalnog rada i drugog stručnog rada ima pojedinac, porodica i društvena grupa radi zaštite svojih prava i
  interesa, a naročito savjetovališni i savjetodavni rad …'

**Are services a 'form' ('oblik') of social protection?** The law does not define the word. For it: the exception of čl. 26 st. 3 itself names home care, which
is a service ('pružanje raznih usluga', čl. 52), and would not need to if only money were meant; čl. 23 item 7 writes 'drugi oblici usluga'; čl. 173
st. 2 speaks of forms 'za čije se sticanje prava uzimaju prihodi', so there are forms without an income test. Against it: FZ čl. 46
sets the services beside the 'oblici', SBK čl. 13 calls 'korisnik' only who is in material need, and SBK čl. 60 has the centre advise everyone. The reading is an inference:
`no_collision_if_only_benefits` is the other one.

**SBK čl. 56** gives the services to every individual and does not mention čl. 26. In one act the narrower rule prevails, and that is the bar, which speaks only
of recipients of the allowance (`bar_prevails_in_canton`). If čl. 56 were read as lifting the bar, nothing would collide
(`no_collision_if_art56_lifts_the_bar`).

**Priority.** Two legal orders and no clause by which either gives way. The amending law 2/06 was not found.
-/

namespace BihLaw.Findings.Bih4368

open BihLaw
open BihLaw.Findings.Bih4367 (federal cantonal)

/-- A person who turns to the centre for a service of social work (advice in a family or marital crisis) to protect their rights and interests. -/
structure Person where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same service under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Residence in the canton (SBK čl. 24, 165). -/
  resident : Bool
  /-- Recipient of the permanent allowance under SBK čl. 26 and 33. -/
  getsAllowance : Bool
  /-- Lives alone (SBK čl. 26 st. 3). -/
  livesAlone : Bool
  /-- Has receipts on some other ground (SBK čl. 26 st. 3). -/
  otherReceipts : Bool

/-- What the person uses beside what they already have. -/
inductive Use where
  /-- FZ čl. 46, SBK čl. 23 item 6, 56. -/
  | socialWork
  /-- The allowance for care by another person. -/
  | careAllowance
  /-- Home care and help in the home. -/
  | homeCare
  /-- Any other right of SBK čl. 23. -/
  | otherRight
  | nothing
  deriving DecidableEq

/-- FZ čl. 46 st. 1 (quoted above). The purpose is in the situation type; means and the use of another form do not count. Exceptions: FZ čl. 7. -/
def services : Norm Person Use :=
  { source := federal "čl. 46 st. 1"
    scope := fun _ => True
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ u => u = .socialWork }

/-- What the exception of SBK čl. 26 st. 3 leaves to the recipient. The condition 'ako živi sam …' is read with both rights; nothing here depends on it. -/
def Spared (s : Person) (u : Use) : Prop :=
  (u = .careAllowance ∨ u = .homeCare) ∧ s.livesAlone = true ∧ s.otherReceipts = false

/-- SBK čl. 26 st. 3 (quoted above). `form`: which uses are a form of social protection. `lifted`: provisions of the same act that lift the bar. -/
def barWith (form : Use → Prop) (lifted : List (Exception Person)) : Norm Person Use :=
  { source := cantonal "čl. 26 st. 3"
    scope := fun s => s.resident = true ∧ s.getsAllowance = true
    exceptions := lifted
    deontic := .duty fun s u => form u → Spared s u }

/-- The reading adopted: every right of SBK čl. 23 is a form. -/
def bar : Norm Person Use := barWith (fun u => u ≠ .nothing) []

/-- SBK čl. 56 st. 1 (quoted above). -/
def cantonalServices : Norm Person Use :=
  { source := cantonal "čl. 56 st. 1"
    scope := fun s => s.resident = true
    deontic := .permission fun _ u => u = .socialWork }

/-- A citizen of 70 in Bugojno who lives alone on the permanent allowance and asks the centre for advice in a dispute with a divorced child. -/
def witness : Person :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, resident := true, getsAllowance := true, livesAlone := true
    otherReceipts := false }

theorem services_apply : services.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e h
  simp only [services, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The federal law opens the service whatever form of protection the person uses; the canton shuts a recipient of the allowance out of it. -/
theorem conflict : GenuineConflict services bar :=
  ⟨witness, ⟨services_apply, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .socialWork, rfl, fun h => by have := h (by decide); simp [Spared] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If only the other rights are forms, and services are not, nothing collides. -/
theorem no_collision_if_only_benefits (s : Person) : ¬ Collide services (barWith (fun u => u ≠ .nothing ∧ u ≠ .socialWork) []) s :=
  fun ⟨_, _, _, hu, hn⟩ => hn fun h => absurd hu h.2

/-- Within the cantonal law the bar is the narrower rule and prevails over čl. 56. -/
theorem bar_prevails_in_canton : Settled bar cantonalServices :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => And.left h, { witness with getsAllowance := false }, rfl, fun h => Bool.false_ne_true (And.right h)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If čl. 56 were an exception of the bar, nothing would collide. -/
theorem no_collision_if_art56_lifts_the_bar (s : Person) :
    ¬ Collide services (barWith (fun u => u ≠ .nothing) [{ source := cantonal "čl. 56 st. 1", holds := fun s => s.resident = true }]) s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.Mem.head _) hb.1.1

/-- Nothing collides for a person without the permanent allowance. -/
theorem no_collision_without_allowance (s : Person) (h : s.getsAllowance = false) : ¬ Collide services bar s :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih4368
