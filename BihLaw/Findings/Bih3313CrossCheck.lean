import BihLaw.Findings.Bih3312CrossCheck

/-!
# BIH-3313, cross-check (MH-2420)

Second formalization, written from the articles alone: ZDS čl. 59 st. 1 tač. a as Srednjobosanski kanton took it over, against ZKP
čl. 19. The situation, the conduct and čl. 19 are those of the cross-check of BIH-3312.
-/

namespace BihLaw.Findings.Bih3313CrossCheck

open BihLaw.Findings.Bih3312CrossCheck

def takeover (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Srednjobosanskog kantona 7/11"
    article := article }

/-- Čl. 2: the law applies 'do donošenja kantonalnog zakona o državnoj službi'. -/
def untilCantonalLaw : Exception Case where
  source := takeover "čl. 2"
  holds s := s.cantonalCivilServiceLaw = true

/-- Čl. 1: 'Preuzima se u Srednjobosanskom kantonu, kao kantonalni zakon, Zakon o državnoj službi u Federaciji Bosne i
Hercegovine'; čl. 2: it applies 'u kantonalnim i općinskim organima državne službe'. In force on 2 July 2011 (čl. 3). The
version taken over is the one before 4/12, which did not touch čl. 5 st. 6, 58 or 59.

The rule taken over is čl. 59 st. 1 tač. a with čl. 58 st. 1: 'rukovodilac organa državne službe dužan je državnog
službenika odmah suspendirati' when criminal proceedings are opened for an offence 'počinjeno u vršenju službene
dužnosti' on the facts of a disciplinary case; čl. 5 st. 6 (auditors, police, armed forces) is taken over with it. -/
def suspend : Norm Case Conduct where
  source := takeover "čl. 1 (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a)"
  enacted := 20110702
  scope s := (s.body = .cantonal "Srednjobosanski" ∨ s.body = .municipal "Srednjobosanski") ∧ SuspensionPrescribed s
  exceptions := [excludedPersons, untilCantonalLaw]
  deontic := .duty fun _ c => c = .inEffect

theorem collide : Collide suspend consequencesBegin (witness (.cantonal "Srednjobosanski")) := by
  refine ⟨⟨⟨Or.inl rfl, suspension_prescribed_witness _⟩, ?_⟩, begin_applies _, no_conduct _⟩
  intro e he
  simp only [suspend, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [excludedPersons, witness]
  · simp [untilCantonalLaw, witness]

/-- **The conflict.** A civil servant of a body of the canton is indicted for an offence in office punishable by up to
three years, on the facts of a disciplinary case, and not yet judged. The rule applied as cantonal law: suspended at once. ZKP
čl. 19, a federal law that also binds in the canton: the restriction begins only with the convicting judgment. Special
and later rules do not reach across legal orders, and neither text yields to the other. -/
theorem conflict : GenuineConflict suspend consequencesBegin :=
  ⟨witness (.cantonal "Srednjobosanski"), collide, unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih3313CrossCheck
