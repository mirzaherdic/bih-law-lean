import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0924, cross-check (MH-1187)

Second formalization, written without reading `BihLaw.Findings.Bih0924` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1187 and the texts in `corpus/` of the state framework law on scientific
research (Službeni glasnik BiH 43/09) and the law on scientific research of Tuzlanski kanton (Službene novine Tuzlanskog kantona
14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25; no amendment touches čl. 82).

**The texts.**

* State čl. 4 ('Sloboda znanstvenog rada i djelovanja'): "Znanstveni rad ne podliježe nikakvim ograničenjima ili formalnim
  zahtjevima, osim onih koji proizlaze iz poštovanja standarda i etičnosti u znanstvenoistraživačkom radu, zaštite ljudskih prava,
  zaštiti osobne i opće sigurnosti na radu, te zaštiti okoliša."
* State čl. 21: "Entiteti, kantoni i Brčko Distrikt Bosne i Hercegovine svojim će zakonima o znanstvenoistraživačkoj djelatnosti
  urediti pitanja koja nisu propisana ovim Zakonom."
* Cantonal čl. 82: "Ugovorni odnos zaposlenih u naučnoistraživačkim organizacijama može se o naučnom ili stručnom radu kod trećih
  lica ograničiti ili usloviti saglasnošću matične naučnoistraživačke organizacije ako je to predviđeno statutom ili drugim općim
  aktom, ako se radi o naučnom ili stručnom radu koji bi negativno uticao na rad matične naučnoistraživačke organizacije ili ako je
  riječ o ugovoru s organizacijom koja svojom djelatnošću konkuriše matičnoj naučnoistraživačkoj organizaciji s kojom zaposleno lice
  ima ugovor o radu."

**Reading.**

* State čl. 4 names no addressee and allows 'nikakvim' restriction: it is read as binding whoever restricts scientific work, a
  research organisation as well as a public body. The law has no scope article that narrows it; čl. 2 defines the activity by the
  work and not by who employs the researcher. Limiting the contract under which scientific work is done limits that work, and a
  prior consent is a 'formalni zahtjev'.
* The list in čl. 4 is closed. The employer's interest in not being competed with is none of its last three grounds. Whether a body
  would count it under the first, 'standarda i etičnosti', is an open term, whose failure the theorem takes as a hypothesis.
* Čl. 4 protects scientific work only. Cantonal čl. 82 also covers professional work ('stručni rad'), where nothing collides.
* The three cases of čl. 82 are alternatives ('ako …, ako … ili ako …'). The witness meets the first and the third, so it stands
  also if the general act were required in every case.

**Nothing reconciles the two.** Čl. 21 leaves to the cantons only what the state law does not regulate, and čl. 4 regulates the
restrictions on scientific work. Cantonal čl. 6 itself names the freedom of scientific work as a principle, and čl. 82 has no clause
giving way to the state law.

**Changed after the comparison with the first module** (the version written blind is the first commit of this file in MH-1187). It
said without a hypothesis that competition is no matter of standards and ethics; that hid a determination the law leaves to a body,
and the first module's open term is now used here too. `no_collision_if_public_only` was added: the reading of čl. 4 as a guarantee
against public authorities, on which nothing collides. The text does not exclude it, so the finding stays a candidate.

**The witness.** A researcher employed at an institute in Tuzla wants to contract scientific research with another institute that
competes with the employer. The employer's statute makes such contracts subject to its consent, and it requires the consent because
of the competition alone.
-/

namespace BihLaw.Findings.Bih0924CrossCheck

open BihLaw

/-- The work the contract with the third party is about (cantonal čl. 82: 'o naučnom ili stručnom radu'). -/
inductive Work where
  | scientific
  | professional
  | other
  deriving DecidableEq, Repr

/-- A contract an employee has or wants with a third party. -/
structure Situation where
  /-- 'zaposleni u naučnoistraživačkim organizacijama', of Tuzlanski kanton (cantonal čl. 1, 2 st. 1 tač. q) -/
  employeeOfResearchOrganisation : Bool
  /-- 'kod trećih lica' -/
  withThirdParty : Bool
  work : Work
  /-- 'ako je to predviđeno statutom ili drugim općim aktom' -/
  providedByGeneralAct : Bool
  /-- 'koji bi negativno uticao na rad matične … organizacije'; an assessment, which the witness does not use -/
  wouldHarmEmployer : Bool
  /-- 'ugovor s organizacijom koja svojom djelatnošću konkuriše matičnoj … organizaciji' -/
  otherPartyCompetes : Bool
  deriving DecidableEq, Repr

/-- What the restriction arises from: the four grounds of state čl. 4, or something else. -/
inductive Ground where
  | standardsAndEthics
  | humanRights
  | safetyAtWork
  | environment
  /-- the employer's own interest: its general act, harm to its work, competition -/
  | employerInterest
  deriving DecidableEq, Repr

/-- What the home organisation does about the contract. -/
inductive Measure where
  | leaveFree
  /-- 'ograničiti' -/
  | restrict (ground : Ground)
  /-- 'usloviti saglasnošću' -/
  | requireConsent (ground : Ground)
  deriving DecidableEq, Repr

def stateSrc : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 43/09", article := "čl. 4" }

/-- Holds of a contract when protecting the employer's interest against it counts as respect for standards and ethics. -/
def ethicsTerm : OpenTerm Situation :=
  { term := "poštovanja standarda i etičnosti u znanstvenoistraživačkom radu"
    source := stateSrc
    decidedBy := "the research organisation and its ethics body, under court review"
    why := "the law gives no criteria, and a body might count loyalty to the employer or a conflict of interest under it" }

/-- State čl. 4: 'osim onih koji proizlaze iz …'. The employer's interest counts only if it is found to be a matter of standards and
ethics. -/
def Ground.Listed (s : Situation) (g : Ground) : Prop :=
  g ≠ .employerInterest ∨ ethicsTerm.Holds s

/-- State čl. 4: no restriction and no formal requirement, except on a listed ground. -/
def Measure.Free (s : Situation) : Measure → Prop
  | .leaveFree => True
  | .restrict g => g.Listed s
  | .requireConsent g => g.Listed s

/-- State čl. 4, for scientific work. In force on the eighth day after publication on 2 June 2009 (čl. 24). -/
def stateFreedom : Norm Situation Measure where
  source := stateSrc
  enacted := 20090610
  scope s := s.work = .scientific
  deontic := .duty fun s m => m.Free s

/-- Cantonal čl. 82: an employee of a research organisation, a contract on scientific or professional work with a third party, and
one of the three cases. The organisation may then restrict the contract or require its consent, on the ground of its own interest.
In force on the eighth day after publication on 9 October 2017 (čl. 113). -/
def cantonRestriction : Norm Situation Measure where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o naučnoistraživačkom radu"
      gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25", article := "čl. 82" }
  enacted := 20171017
  scope s := s.employeeOfResearchOrganisation = true ∧ s.withThirdParty = true ∧
    (s.work = .scientific ∨ s.work = .professional) ∧
    (s.providedByGeneralAct = true ∨ s.wouldHarmEmployer = true ∨ s.otherPartyCompetes = true)
  deontic := .permission fun _ m => m = .restrict .employerInterest ∨ m = .requireConsent .employerInterest

/-- The employer's interest is no ground of state čl. 4 unless it is a matter of standards and ethics. -/
theorem employerInterest_not_listed {s : Situation} (h : ¬ ethicsTerm.Holds s) :
    ¬ Ground.employerInterest.Listed s :=
  fun hl => hl.elim (fun hn => hn rfl) h

/-- The norms collide in every case of čl. 82 that concerns scientific work, whichever of its three cases it is. -/
theorem collide_of_scientific {s : Situation} (hw : s.work = .scientific) (hc : cantonRestriction.scope s)
    (h : ¬ ethicsTerm.Holds s) :
    Collide stateFreedom cantonRestriction s :=
  ⟨Norm.applies_of_no_exceptions rfl hw, Norm.applies_of_no_exceptions rfl hc,
    .requireConsent .employerInterest, Or.inr rfl, employerInterest_not_listed h⟩

/-- For professional work čl. 82 collides with nothing in čl. 4. -/
theorem no_collision_of_professional {s : Situation} (hw : s.work = .professional) :
    ¬ Collide stateFreedom cantonRestriction s := by
  intro h
  have hs : s.work = .scientific := h.1.1
  rw [hw] at hs
  cases hs

/-- State čl. 4 read as a guarantee against public authorities only: it says nothing of what an employer does about its employee's
contract. -/
def stateFreedomPublicOnly : Norm Situation Measure :=
  { stateFreedom with deontic := .duty fun _ _ => True }

/-- On that reading nothing collides. -/
theorem no_collision_if_public_only (s : Situation) : ¬ Collide stateFreedomPublicOnly cantonRestriction s := by
  rintro ⟨_, _, _, _, hd⟩
  exact hd trivial

def researcher : Situation :=
  { employeeOfResearchOrganisation := true, withThirdParty := true, work := .scientific, providedByGeneralAct := true
    wouldHarmEmployer := false, otherPartyCompetes := true }

/-- A researcher of an institute in Tuzla contracts scientific research with a competing institute. Cantonal čl. 82 lets the employer
make the contract subject to its consent because of the competition; state čl. 4 frees scientific work from every formal requirement
that does not arise from its four grounds, provided the competition is not found to be a matter of standards and ethics. Two legal orders, neither norm yields. -/
theorem conflict (h : ¬ ethicsTerm.Holds researcher) : GenuineConflict stateFreedom cantonRestriction :=
  ⟨researcher, collide_of_scientific rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩ h,
    unsettled_of_order_ne (by simp [stateFreedom, stateSrc, cantonRestriction]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0924CrossCheck
