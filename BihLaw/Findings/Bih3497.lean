import BihLaw.Findings.Bih3495

/-!
# BIH-3497: a person once sentenced to prison, or convicted of an economic or financial offence, may not be a member of a bank's supervisory board or management, without a limit of time (Zakon o bankama Republike Srpske čl. 59 st. 2 tač. 1, čl. 69 st. 2 tač. 3) vs bans from a conviction last at most five years after the punishment and never follow a fine or a suspended sentence (RS Krivični zakonik čl. 88 st. 2, 89 st. 4, 86 st. 2)

Formalized in MH-2472, with the shared model of `BihLaw/Findings/Bih3495.lean` (Krivični zakonik, KZ, quoted there, with the readings and what is outside the situation type).

**The banking law.** Zakon o bankama Republike Srpske, Službeni glasnik Republike Srpske 4/17 (17. 1. 2017), in force on the eighth day after publication (čl. 296), 25. 1. 2017. 45/25 čl. 6 reworded only tač. 7
of čl. 59 st. 2; čl. 69 was not amended.
* čl. 59 st. 2: 'Član nadzornog odbora banke ne može biti lice: 1) koje je pravosnažno osuđeno za krivično djelo na bezuslovnu kaznu zatvora ili pravosnažno osuđeno za krivično djelo i privredni prestup iz
  oblasti privrednog i finansijskog kriminala ili se protiv tog lica vodi postupak za ova djela, što ga čini nepodobnim za obavljanje te funkcije, …'.
* čl. 69 st. 2: 'Član uprave banke ne može biti lice: … 3) koje je pravosnažno osuđeno za krivično djelo na bezuslovnu kaznu zatvora ili pravosnažno osuđeno za krivično djelo iz oblasti privrednog i finansijskog
  kriminala ili se protiv tog lica vodi postupak za ova djela …, što ga čini nepodobnim za obavljanje te funkcije, …'.
* čl. 70 st. 10 tač. 1: the Agency refuses its consent if the candidate for the management 'ne ispunjava uslove'.
A bank is a company, so the bar closes a function in 'privrednim društvima' (KZ čl. 87 st. 2 tač. 1). Pending proceedings, economic offences ('privredni prestup') and the misdemeanours of čl. 69 are not claimed.

**'Što ga čini nepodobnim za obavljanje te funkcije'** is read as the law's own statement of what the conviction does: st. 2 opens with 'ne može biti lice', names no body that would weigh the case, and where it wants
an assessment it says so ('a što cijeni Agencija', čl. 59 st. 2 tač. 4, čl. 69 st. 2 tač. 1). If the words left an assessment, nothing would collide while the person is found fit, and the collision would stay when
the person is found unfit because of the conviction (`no_collision_if_found_fit`, `conflict_if_found_unfit`).

**Priority.** As in BIH-3495: the bar (January 2017) is the special and earlier rule, KZ (July 2017) the general and later one; no clause orders them. The two laws are half a year apart.
-/

namespace BihLaw.Findings.Bih3497

open BihLaw Bih3495

def bankSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske", gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- The convictions both provisions name: any offence with a prison sentence that is not suspended, or, whatever the sanction, an offence 'iz oblasti privrednog i finansijskog kriminala'. Only the chapter on the
economy and payments (GLAVA XXI) is placed there; other offences are left out, which can only remove collisions. -/
def covers (o : Offence) (s : Sanction) : Prop := s.IsPrison ∨ o = .economy

/-- Čl. 59 st. 2 tač. 1 (quoted above). In force 25. 1. 2017. -/
def cl59 : Norm Person Decision := bar (bankSource "čl. 59 st. 2 tač. 1") 20170125 .bankSupervisoryBoard covers

/-- Čl. 69 st. 2 tač. 3 (quoted above). In force 25. 1. 2017. -/
def cl69 : Norm Person Decision := bar (bankSource "čl. 69 st. 2 tač. 3") 20170125 .bankManagement covers

theorem acts_ne (a : String) : (kzSource "").act ≠ (bankSource a).act := by
  show "Krivični zakonik Republike Srpske" ≠ "Zakon o bankama Republike Srpske"
  decide

theorem unsettled : ¬ Settled (kz true laidDown) cl59 ∧ ¬ Settled cl59 (kz true laidDown) :=
  unsettled_earlier_bar rfl rfl (acts_ne _) (by decide) (by decide) (by decide)

theorem unsettled_management : ¬ Settled (kz true laidDown) cl69 ∧ ¬ Settled cl69 (kz true laidDown) :=
  unsettled_earlier_bar rfl rfl (acts_ne _) (by decide) (by decide) (by decide)

/-- The witness in words: an economist sentenced to three and a half years of prison for an offence of the autumn of 2017 that has nothing to do with business served them by June 2021 and has no other conviction.
In December 2026 the shareholders propose them for the supervisory board. The conviction is deleted only ten years after the punishment (čl. 90 st. 2 tač. 5), so čl. 59 st. 2 bars them; under KZ čl. 88 st. 2 every
ban from the conviction ended half a year ago and čl. 89 st. 4 gives them every right. -/
theorem conflict : GenuineConflict (kz true laidDown) cl59 :=
  ⟨served .bankSupervisoryBoard .other, collide_after_prison _ _ _ _ _ _ _ (Or.inl trivial), unsettled⟩

/-- The same person as a member of the management (čl. 69). -/
theorem conflict_management : GenuineConflict (kz true laidDown) cl69 :=
  ⟨served .bankManagement .other, collide_after_prison _ _ _ _ _ _ _ (Or.inl trivial), unsettled_management⟩

/-- A second case: an economist fined for disclosing a business secret (KZ čl. 259 st. 1, GLAVA XXI) paid the fine a year ago. Čl. 86 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflictAt (kz true laidDown) cl59 (fined .bankSupervisoryBoard .economy) :=
  ⟨collide_after_fine _ _ _ _ _ _ (Or.inr rfl), unsettled⟩

theorem conflict_after_fine_management : GenuineConflictAt (kz true laidDown) cl69 (fined .bankManagement .economy) :=
  ⟨collide_after_fine _ _ _ _ _ _ (Or.inr rfl), unsettled_management⟩

/-! ## Readings not taken -/

/-- The case after prison collides also if the bar were no legal consequence of the conviction. -/
theorem conflict_on_either_reading (c : Bool) : (∃ p, Collide (kz c laidDown) cl59 p) ∧ ∃ p, Collide (kz c laidDown) cl69 p :=
  ⟨⟨_, collide_after_prison c _ _ _ _ .other _ (Or.inl trivial)⟩, ⟨_, collide_after_prison c _ _ _ _ .other _ (Or.inl trivial)⟩⟩

/-- Čl. 59 if its closing words left an assessment: it bars only whom the conviction makes `unfit` in the body's judgment. -/
def cl59IfAssessed (unfit : Person → Prop) : Norm Person Decision :=
  { cl59 with scope := fun p => cl59.scope p ∧ unfit p }

theorem no_collision_if_found_fit (unfit : Person → Prop) {p : Person} (h : ¬ unfit p) : ¬ Collide (kz true laidDown) (cl59IfAssessed unfit) p :=
  fun hc => h hc.2.1.1.2

theorem conflict_if_found_unfit (unfit : Person → Prop) (h : unfit (served .bankSupervisoryBoard .other)) : GenuineConflict (kz true laidDown) (cl59IfAssessed unfit) := by
  have hc := collide_after_prison true laidDown (bankSource "čl. 59 st. 2 tač. 1") 20170125 .bankSupervisoryBoard .other covers (Or.inl trivial)
  refine ⟨_, ⟨hc.1, Norm.applies_of_no_exceptions rfl ⟨hc.2.1.1, h⟩, .accept, rfl, fun h => Decision.noConfusion h⟩, ?_⟩
  have hs : PrevailsBy .specialis (cl59IfAssessed unfit) (kz true laidDown) :=
    ⟨rfl, rfl, fun _ hp => ⟨hp.1.1, Or.inl rfl⟩, fined .other .other, ⟨rfl, Or.inl rfl⟩, fun hp => Right.noConfusion hp.1.2.1⟩
  exact (unsettled_specialis_posterior hs ⟨rfl, rfl, acts_ne "", by show (0 : Nat) < 20170125; decide, by show (20170125 : Nat) < 20170718; decide⟩).symm

/-- KZ cut in two (BIH-3495, "Readings"): an effect of the cut, not a reading of the law. -/
theorem settled_if_taken_apart : Settled (kz false laidDown) cl59 :=
  settled_taken_apart (o := .economy) rfl rfl (acts_ne _) (by decide) (by decide) (Or.inr rfl)

end BihLaw.Findings.Bih3497
