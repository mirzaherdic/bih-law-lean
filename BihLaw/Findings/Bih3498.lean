import BihLaw.Findings.Bih3495

/-!
# BIH-3498: a person once sentenced to more than six months of prison may not be an arbitrator or conciliator in labour disputes, without a limit of time (Zakon o mirnom rješavanju radnih sporova čl. 41 st. 1 tač. 3) vs bans from a conviction last at most five years after the punishment (RS Krivični zakonik čl. 88 st. 2, 89 st. 4)

Formalized in MH-2472, with the shared model of `BihLaw/Findings/Bih3495.lean` (Krivični zakonik, KZ, quoted there, with the readings and what is outside the situation type).

**The law on labour disputes.** Zakon o mirnom rješavanju radnih sporova, Službeni glasnik Republike Srpske 91/16 (28. 10. 2016), in force on the eighth day after publication (čl. 55), 5. 11. 2016; not amended.
* čl. 41 st. 1: 'Za arbitra i miritelja može da bude imenovano lice koje ispunjava sljedeće uslove: … 3) da nije osuđivano na bezuslovnu zatvorsku kaznu u trajanju dužem od šest mjeseci.'
* čl. 42, 43: the Economic and Social Council appoints them after a public competition. čl. 4, 45, 49: they are entered in the register of the Agency, a public institution, and lose the capacity when that condition
  is no longer met. So the bar closes a function in a legal person (KZ čl. 87 st. 2 tač. 1), or a calling (tač. 3).

**Readings.** The article words the bar as a condition of appointment, more plainly than the laws of BIH-3495 to 3497 do. Nothing turns on it: the bar follows prison only, and after prison čl. 89 st. 4 leaves no limit but a
security measure and a legal consequence that still runs (`conflict_if_mere_condition`, with the priority rules). Nor does it matter here whether KZ is taken as one rule or only its half on prison: the bar is the narrower
rule either way, and that theorem is about the half.

**Priority.** As in BIH-3495: the bar is the special and earlier rule, KZ the general and later one; no clause orders them.
-/

namespace BihLaw.Findings.Bih3498

open BihLaw Bih3495

/-- 'bezuslovnu zatvorsku kaznu u trajanju dužem od šest mjeseci', for any offence. -/
def overSixMonths (s : Sanction) : Prop := ∃ m, s = .prison m ∧ 6 < m

/-- Čl. 41 st. 1 tač. 3 (quoted above). In force 5. 11. 2016. -/
def cl41 : Norm Person Decision :=
  bar { jurisdiction := .rs, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova", gazette := "Službeni glasnik Republike Srpske 91/16", article := "čl. 41 st. 1 tač. 3" }
    20161105 .arbitrator fun _ s => overSixMonths s

theorem acts_ne : (kzSource "").act ≠ cl41.source.act := by
  show "Krivični zakonik Republike Srpske" ≠ "Zakon o mirnom rješavanju radnih sporova"
  decide

/-- The witness in words: a lawyer with three years of work on labour relations was sentenced to three and a half years of prison for an offence of the autumn of 2017, served them by June 2021 and has no other
conviction. In December 2026 they apply to be a conciliator. The conviction is deleted only ten years after the punishment (čl. 90 st. 2 tač. 5), so čl. 41 bars them; under KZ čl. 88 st. 2 every ban from the
conviction ended half a year ago and čl. 89 st. 4 gives them every right. -/
theorem conflict : GenuineConflict (kz true laidDown) cl41 :=
  ⟨served .arbitrator .other, collide_after_prison _ _ _ _ _ _ _ ⟨42, rfl, by decide⟩, unsettled_earlier_bar rfl rfl acts_ne (by decide) (by decide) (by decide)⟩

/-- The same conflict if the condition is no legal consequence of the conviction, on the half of KZ about prison alone. -/
theorem conflict_if_mere_condition : GenuineConflict (kz false laidDown) cl41 := by
  refine ⟨served .arbitrator .other, collide_after_prison _ _ _ _ _ _ _ ⟨42, rfl, by decide⟩, ?_⟩
  have hs : PrevailsBy .specialis cl41 (kz false laidDown) := by
    refine ⟨rfl, rfl, fun p hp => ⟨hp.1, Or.inr ?_⟩, served .other .other, ⟨rfl, Or.inr trivial⟩, fun hp => Right.noConfusion hp.2.1⟩
    obtain ⟨m, hm, _⟩ := hp.2.2.1
    rw [hm]
    trivial
  exact (unsettled_specialis_posterior hs ⟨rfl, rfl, acts_ne, by decide, by decide⟩).symm

/-- Control: a sentence of six months or less is outside the bar. -/
theorem no_bar_up_to_six_months {p : Person} {m : Nat} (h : p.sanction = .prison m) (hm : m ≤ 6) : ¬ cl41.applies p := by
  intro ha
  obtain ⟨k, hk, hlt⟩ := ha.1.2.2.1
  rw [h] at hk
  cases hk
  omega

end BihLaw.Findings.Bih3498
