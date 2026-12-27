import BihLaw.Findings.Bih3312CrossCheck

/-!
# BIH-3315, cross-check (MH-2420)

Second formalization, written from the articles alone: ZDS čl. 59 st. 1 tač. a as a decree of the Government of Hercegovačko-neretvanski kanton applies it, against ZKP
čl. 19. The situation, the conduct and čl. 19 are those of the cross-check of BIH-3312.
-/

namespace BihLaw.Findings.Bih3315CrossCheck

open BihLaw.Findings.Bih3312CrossCheck

def takeover (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .bylaw
    act := "Uredba o primjeni Zakona o državnoj službi u Federaciji Bosne i Hercegovine u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 1/12, 1/14"
    article := article }

/-- Čl. 2: the law applies 'do donošenja kantonalnog zakona o državnim službenicima i namještenicima'. -/
def untilCantonalLaw : Exception Case where
  source := takeover "čl. 2"
  holds s := s.cantonalCivilServiceLaw = true

/-- Čl. 1 st. 1: the Zakon o državnoj službi 'primjenjivat će se kao kantonalni zakon u Hercegovačko-neretvanskom
kantonu', except its čl. 37 and 22c and čl. 9 of 4/12, so čl. 58 and 59 apply. The decree names no bodies; the scope is the
canton's own, the narrower reading. In force on 15 February 2012 (čl. 4). It is a decree (`rank` `bylaw`), although
čl. 74a of the ZDS speaks of 'zakonima kantona': whether that is enough is not decided here.

The rule taken over is čl. 59 st. 1 tač. a with čl. 58 st. 1: 'rukovodilac organa državne službe dužan je državnog
službenika odmah suspendirati' when criminal proceedings are opened for an offence 'počinjeno u vršenju službene
dužnosti' on the facts of a disciplinary case; čl. 5 st. 6 (auditors, police, armed forces) is taken over with it. -/
def suspend : Norm Case Conduct where
  source := takeover "čl. 1 st. 1 (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a)"
  enacted := 20120215
  scope s := s.body = .cantonal "Hercegovačko-neretvanski" ∧ SuspensionPrescribed s
  exceptions := [excludedPersons, untilCantonalLaw]
  deontic := .duty fun _ c => c = .inEffect

theorem collide : Collide suspend consequencesBegin (witness (.cantonal "Hercegovačko-neretvanski")) := by
  refine ⟨⟨⟨rfl, suspension_prescribed_witness _⟩, ?_⟩, begin_applies _, no_conduct _⟩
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
  ⟨witness (.cantonal "Hercegovačko-neretvanski"), collide, unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih3315CrossCheck
