import BihLaw.Findings.Bih3495

/-!
# BIH-3496: a person punished for an economic offence or a breach of official duty may not be a member of the RS Commission for Concessions, without a limit of time (Zakon o koncesijama čl. 48 st. 4 tač. a) vs bans from a conviction last at most five years after the punishment and never follow a fine or a suspended sentence (RS Krivični zakonik čl. 88 st. 2, 89 st. 4, 86 st. 2)

Formalized in MH-2472, with the shared model of `BihLaw/Findings/Bih3495.lean` (Krivični zakonik, KZ, quoted there, with the readings and what is outside the situation type).

**The concessions law.** Zakon o koncesijama, Službeni glasnik Republike Srpske 59/13 (15. 7. 2013), in force on the eighth day after publication (čl. 70), 23. 7. 2013; 16/18, 70/20 and 111/21 did not touch čl. 48.
* čl. 48 st. 4: 'Članovi Komisije za koncesije ne mogu: a) biti lica koja su kažnjavana za krivična djela protiv privrede i platnog prometa i povrede službene dužnosti ili se protiv njih vodi krivični
  postupak, …'. The bar while proceedings are pending is not claimed. 'I' joins two groups of offences, not two conditions; read as two, the bar would hardly ever apply.
* čl. 47 st. 1: the Commission is 'stalno i nezavisno regulatorno tijelo sa svojstvom pravnog lica', so the bar closes a function in a legal person (KZ čl. 87 st. 2 tač. 1). čl. 48 st. 1: the National
  Assembly appoints the members.
* čl. 50 tač. b (dismissal of a member convicted during the mandate) is another rule and not claimed.

**Priority.** As in BIH-3495: the bar is the special and earlier rule, KZ the general and later one; no clause orders them. The later amendments changed other articles; an amendment does not date the articles
it leaves alone.
-/

namespace BihLaw.Findings.Bih3496

open BihLaw Bih3495

/-- Čl. 48 st. 4 tač. a (quoted above): 'kažnjavana', by any sanction, read as 'osuđivana' and so ending with the deletion. In force 23. 7. 2013. -/
def cl48 : Norm Person Decision :=
  bar { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama", gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21", article := "čl. 48 st. 4 tač. a" }
    20130723 .concessionCommission fun o _ => o = .economy ∨ o = .officialDuty

theorem acts_ne : (kzSource "").act ≠ cl48.source.act := by
  show "Krivični zakonik Republike Srpske" ≠ "Zakon o koncesijama"
  decide

theorem unsettled : ¬ Settled (kz true laidDown) cl48 ∧ ¬ Settled cl48 (kz true laidDown) :=
  unsettled_earlier_bar rfl rfl acts_ne (by decide) (by decide) (by decide)

/-- The witness in words: an economist sentenced to three and a half years of prison for abusing the position of a responsible person in the autumn of 2017 (KZ čl. 249 st. 2, GLAVA XXI) served them by June 2021,
has no other conviction and is proposed in December 2026 as a member of the Commission. The conviction is deleted only ten years after the punishment (čl. 90 st. 2 tač. 5), so čl. 48 st. 4 bars them; under KZ
čl. 88 st. 2 every ban from the conviction ended half a year ago and čl. 89 st. 4 gives them every right. -/
theorem conflict : GenuineConflict (kz true laidDown) cl48 :=
  ⟨served .concessionCommission .economy, collide_after_prison _ _ _ _ _ _ _ (Or.inl rfl), unsettled⟩

/-- A second case: an economist fined for disclosing a business secret (KZ čl. 259 st. 1) paid the fine a year ago. Čl. 86 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflictAt (kz true laidDown) cl48 (fined .concessionCommission .economy) :=
  ⟨collide_after_fine _ _ _ _ _ _ (Or.inl rfl), unsettled⟩

/-- The case after prison collides also if the bar were no legal consequence of the conviction. -/
theorem conflict_on_either_reading (c : Bool) : ∃ p, Collide (kz c laidDown) cl48 p :=
  ⟨_, collide_after_prison c _ _ _ _ .economy _ (Or.inl rfl)⟩

/-- KZ cut in two (BIH-3495, "Readings"): an effect of the cut, not a reading of the law. -/
theorem settled_if_taken_apart : Settled (kz false laidDown) cl48 :=
  settled_taken_apart (o := .economy) rfl rfl acts_ne (by decide) (by decide) (Or.inl rfl)

end BihLaw.Findings.Bih3496
