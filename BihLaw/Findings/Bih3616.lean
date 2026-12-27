import BihLaw.Defeasible

/-!
# BIH-3616 (rejected): insurance after the policyholder's bankruptcy (Brčko Zakon o obligacionim odnosima čl. 923 st. 1 vs Zakon o stečaju čl. 124 st. 1, 3)

Formalized in MH-2442 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and
Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25).

The counterpart of BIH-3392 (FBiH, MH-2382): the articles read the same and the answer is the same. Two questions, decided apart.

**1. The insurer rescinds after the trustee chose performance** (čl. 923 st. 1, 'svaka strana ima pravo da raskine', against čl. 124 st. 1). Čl. 124 st. 1
is itself a permission: the trustee 'može … da zahtijeva ispunjenje'. It does not forbid the partner to use a right to end the contract that another law
gives. Where the bankruptcy law wants that, it says so: čl. 64 st. 1 ('ne može otkazati', the preliminary proceedings) and čl. 132 ('druga strana ne može
otkazati', leases). Čl. 136 st. 1 voids contracts that exclude čl. 124 to 135, not rights from a law. Performance is owed as the contract stands,
with its right to rescind. So nothing collides (`no_collision_rescission`). This is an inference from the law's structure, not a clause.

**2. The trustee was called on, did not answer in time, and an insured event happens.** 'Osiguranje se nastavlja', so the estate may ask for the sum
(čl. 919 st. 1); by čl. 124 st. 3 the trustee 'ne može zahtijevati ispunjenje ugovora'. These do collide (`collide_silence`). The conditions cross: čl. 923
needs no call and no silence, čl. 124 st. 3 covers every contract of the debtor. The later bankruptcy law prevails (`settled_silence`).

The readings not taken are proved as controls: a partner bound by the trustee's choice (`genuine_if_partner_bound`), and čl. 124 taken as one regime
with the call and the silence as limits on the claim (`genuine_if_one_regime`). In both čl. 923 is the special and earlier rule.

That the SFRJ law applies in the District as its own law is an inference (`corpus/sources/brcko.md`). The rejection does not need it: if the law did not apply, there would be
no second norm.
-/

namespace BihLaw.Findings.Bih3616

open BihLaw

/-- A contract of a debtor over whom bankruptcy proceedings are open. -/
structure Case where
  /-- An insurance to which the chapter applies (not marine insurance, insurance of claims or reinsurance, čl. 899), running at the opening, of which
  the debtor is the policyholder. -/
  insurance : Bool
  /-- 'stečajni dužnik … nisu ispunili ili nisu u potpunosti ispunili': the debtor still owes something. -/
  debtorOwes : Bool
  /-- The same for its partner. -/
  partnerOwes : Bool
  /-- A running insurer still owes cover. -/
  runningOwes : insurance = true → partnerOwes = true
  /-- 'u roku od tri meseca od otvaranja stečaja'. -/
  withinThreeMonths : Bool
  /-- Nobody has rescinded yet. -/
  inForce : Bool
  /-- 'ako ga druga strana pozove na vršenje prava izbora' (čl. 124 st. 2). -/
  called : Bool
  /-- The trustee declared within 15 days of the opening that performance is chosen (st. 2, 3). -/
  chosen : Bool

def zoo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89", article }

def stecaj (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- 'stečajni dužnik ili njegov saugovarač … nisu ispunili ili nisu u potpunosti ispunili dvostrano obavezujući ugovor' (čl. 124 st. 1), read as
printed: 'ili', one of the two is enough. -/
def Unperformed (s : Case) : Prop := s.debtorOwes = true ∨ s.partnerOwes = true

/-! ## 1. The insurer's right to rescind -/

/-- What the parties do. -/
inductive Act where
  /-- The trustee asks for performance. -/
  | demand
  /-- The insurer rescinds. -/
  | rescind
  | nothing
  deriving DecidableEq, Repr

/-- Čl. 923 st. 1: 'svaka strana ima pravo da raskine ugovor o osiguranju u roku od tri meseca od otvaranja stečaja'. In force 1. 10. 1978. -/
def mayRescind : Norm Case Act :=
  { source := zoo "čl. 923 st. 1"
    enacted := 19781001
    scope := fun s => s.insurance = true ∧ s.inForce = true ∧ s.withinThreeMonths = true
    deontic := .permission fun _ a => a = .rescind }

/-- Čl. 124 st. 1: 'Stečajni upravnik može, ako … nisu u potpunosti ispunili dvostrano obavezujući ugovor, umjesto stečajnog dužnika da ispuni ugovor i
da zahtijeva ispunjenje od druge strane.' In force 29. 6. 2019 (16/19; no later amendment changes the result, since any date is after 1978). -/
def trusteeMayDemand : Norm Case Act :=
  { source := stecaj "čl. 124 st. 1"
    enacted := 20190629
    scope := Unperformed
    deontic := .permission fun _ a => a = .demand }

/-- Two permissions, neither of which forbids what the other allows. -/
theorem no_collision_rescission (s : Case) : ¬ Collide mayRescind trusteeMayDemand s := fun h => h.2.2

/-! ## 2. The trustee's silence -/

/-- Whether the trustee claims the insured sum. -/
inductive Claim where
  | claim
  | leave
  deriving DecidableEq, Repr

/-- Čl. 923 st. 1: 'U slučaju stečaja ugovarača osiguranja, osiguranje se nastavlja'. With čl. 919 st. 1 ('Kad se dogodi osigurani slučaj, osiguravač je
dužan isplatiti naknadu ili svotu određenu ugovorom') the estate may ask for the sum while nobody has rescinded. -/
def continues : Norm Case Claim :=
  { source := zoo "čl. 923 st. 1"
    enacted := 19781001
    scope := fun s => s.insurance = true ∧ s.inForce = true
    deontic := .permission fun _ c => c = .claim }

/-- Čl. 124 st. 3: 'Ako stečajni upravnik u roku iz stava 2 ovog člana ne dostavi izjavu, ne može zahtijevati ispunjenje ugovora.' St. 2: 'najkasnije u
roku 15 dana od dana otvaranja stečajnog postupka …, ako ga druga strana pozove na vršenje prava izbora'. -/
def choiceLost : Norm Case Claim :=
  { source := stecaj "čl. 124 st. 3"
    enacted := 20190629
    scope := fun s => Unperformed s ∧ s.called = true ∧ s.chosen = false
    deontic := .duty fun _ c => c ≠ .claim }

/-- A property insurance with a later premium still to come; the insurer called on the trustee, who did not answer. -/
def silent : Case :=
  { insurance := true, debtorOwes := true, partnerOwes := true, runningOwes := fun _ => rfl, withinThreeMonths := true, inForce := true
    called := true, chosen := false }

theorem collide_silence : Collide continues choiceLost silent :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, .claim, rfl, fun h => h rfl⟩

/-- An insurance on which nobody called the trustee; another contract on which the trustee was silent. -/
theorem conditions_cross : ¬ MoreSpecific continues choiceLost ∧ ¬ MoreSpecific choiceLost continues :=
  ⟨not_moreSpecific_of (t := { silent with called := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := { silent with insurance := false, runningOwes := fun _ => rfl }) ⟨Or.inl rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- *Lex posterior*: the trustee who let the time pass may not claim under the contract. -/
theorem settled_silence : Settled choiceLost continues := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection: neither pair is a genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict mayRescind trusteeMayDemand ∧ ¬ GenuineConflict continues choiceLost :=
  ⟨fun ⟨s, h⟩ => no_collision_rescission s h.1, fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_silence) h⟩

/-! ## The readings not taken -/

/-- Čl. 124 st. 1 if the trustee's choice bound the partner to the contract. -/
def partnerBound : Norm Case Act :=
  { trusteeMayDemand with deontic := .duty fun s a => s.chosen = true → a ≠ .rescind }

/-- Control: then the special rule (a running insurance is always a contract not yet fully performed) is the earlier, the general one the later. -/
theorem genuine_if_partner_bound : GenuineConflict mayRescind partnerBound :=
  ⟨{ silent with chosen := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .rescind, rfl, fun h => h rfl rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun s h => Or.inr (s.runningOwes h.1), { silent with insurance := false, runningOwes := fun _ => rfl }, Or.inl rfl,
        fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 124 as one regime for every contract not fully performed, the call and the silence being limits on the claim. -/
def oneRegime : Norm Case Claim :=
  { choiceLost with
    scope := Unperformed
    deontic := .duty fun s c => s.called = true → s.chosen = false → c ≠ .claim }

/-- Control: compared so, čl. 923 is special and earlier, and the conflict is genuine. -/
theorem genuine_if_one_regime : GenuineConflict continues oneRegime :=
  ⟨silent,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .claim, rfl, fun h => h rfl rfl rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun s h => Or.inr (s.runningOwes h.1), { silent with insurance := false, runningOwes := fun _ => rfl }, Or.inl rfl,
        fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3616
