import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2375 (rejected): criminal investigation of a judge or prosecutor of the Brčko District for an act in office: not prevented by immunity (Zakon o VSTV čl. 87 st. 2) vs no criminal liability for acts in office (Statut Brčko distrikta čl. 74)

Formalized in MH-1784.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 87 st. 2 (Brčko's courts and prosecutor's office: čl. 18 tač. i): 'Posjedovanje imuniteta
neće spriječiti ili odgoditi istragu u krivičnom ili građanskom postupku koja se o nekoj stvari u skladu sa zakonom vodi protiv sudije ili tužioca.'

Statut Brčko distrikta čl. 74: 'Sudije, advokati Kancelarije za pravnu pomoć, pravobranioci i tužioci ne mogu biti krivično ni građanskopravno odgovorni za djela
počinjena i mišljenja izražena u vršenju svojih dužnosti.'

**Why nothing collides.** The state law allows an investigation. The Statute excludes liability: that a judge is held liable, criminally or in civil law. Unlike
Ustav Federacije čl. IV.C.5 st. 2 ('neće biti krivično gonjeni', BIH-2373) and Ustav Županije Zapadnohercegovačke čl. 55 st. 2 (BIH-2374), it does not
speak of prosecution. An investigation holds nobody liable, so an investigation that ends without a judgment against the judge honours both
(`not_genuine`). Čl. 87 st. 2 allows no judgment.

Controls: a conviction would breach the Statute (`conviction_breaches_statute`), so the duty is not empty; and only if 'odgovorni' were read as shielding from every
proceeding would the two collide (`collision_if_no_proceedings`), a reading the words do not give.
-/

namespace BihLaw.Findings.Bih2375

/-- A judge or prosecutor of the District suspected of an offence. -/
structure Case where
  /-- The act was done, or the opinion given, in the performance of the office. -/
  inOffice : Bool
  /-- The investigation accords with the procedure law. -/
  lawful : Bool
  deriving Repr, DecidableEq

/-- How far the authorities go. -/
inductive Conduct where
  | nothing
  | investigate
  | holdLiable
  deriving Repr, DecidableEq

def stateLaw : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article := "čl. 87 st. 2" }

def statute : Source :=
  { jurisdiction := .brcko, rank := .constitution,
    act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article := "čl. 74" }

/-- State law čl. 87 st. 2 (quoted above). Condition encoded: the investigation accords with the law. Permitted: it is run. -/
def mayInvestigate : Norm Case Conduct :=
  { source := stateLaw
    scope := fun s => s.lawful = true
    deontic := .permission fun _ c => c = .investigate }

/-- Statut čl. 74 (quoted above). Condition encoded: an act or opinion in the performance of the office. Compliant: nobody is held liable for it. -/
def noLiability : Norm Case Conduct :=
  { source := statute
    scope := fun s => s.inOffice = true
    deontic := .duty fun _ c => c ≠ .holdLiable }

/-- The investigation the state law allows never holds the judge liable, so the two never collide. -/
theorem not_genuine : ¬ GenuineConflict mayInvestigate noLiability := by
  intro ⟨_, ⟨_, _, c, hc, hn⟩, _⟩
  have hc' : c = .investigate := hc
  subst hc'
  exact hn (fun h => Conduct.noConfusion h)

/-- Control: holding the judge liable for an act in office breaches the Statute. -/
theorem conviction_breaches_statute :
    ∃ s, noLiability.applies s ∧ ∀ f, noLiability.deontic = .duty f → ¬ f s .holdLiable :=
  ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ hf => by cases hf; exact fun h => h rfl⟩

/-- Čl. 74 read as shielding from every proceeding: the reading not taken. -/
def noProceedings : Norm Case Conduct :=
  { noLiability with deontic := .duty fun _ c => c = .nothing }

/-- Control: only on that reading would the two collide. -/
theorem collision_if_no_proceedings : GenuineConflict mayInvestigate noProceedings :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.investigate, rfl, fun h => Conduct.noConfusion h⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2375
