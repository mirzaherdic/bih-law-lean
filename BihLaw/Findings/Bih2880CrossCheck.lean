import BihLaw.Defeasible

/-!
# BIH-2880, cross-check (MH-2744)

A person in Županija Zapadnohercegovačka reports the prohibited weapon they hold. Zakon o oružju i streljivu čl. 90
st. 3: "Protiv osoba iz stavka (1) ovog članka neće se voditi sudski postupak." The FBiH Zakon o krivičnom postupku
čl. 18 has the prosecutor prosecute an offence of which there is evidence, and the Krivični zakon leaves freedom from
prosecution for its own offences to the Parliament of the Federation (čl. 122 st. 2).

Written from the articles in `corpus/` and the claim only. Changed after the comparison with the first module: 'postoje dokazi'
is an open term here too, no longer a plain fact of the case.
-/

namespace BihLaw.Findings.Bih2880CrossCheck

open BihLaw

/-- A person who holds a weapon or ammunition. -/
structure Holder where
  /-- Its acquisition, holding and carrying is "zabranjeno" under the cantonal law (čl. 90 st. 1, čl. 10 tač. a). -/
  prohibited : Bool
  /-- A member of the army, police or another state body who carries it under its rules (čl. 2). -/
  exemptMember : Bool
  /-- Residence or seat in the canton (čl. 90 st. 1). -/
  inCanton : Bool
  /-- Reported to the Policijska uprava within five years of the law's entry into force (čl. 90 st. 1). -/
  reportedInTime : Bool
  /-- "neovlašćeno drži" (KZ čl. 371 st. 1). -/
  unauthorised : Bool
  /-- A firearm, ammunition or explosive "čija nabavka građanima uopće nije dozvoljena" (KZ čl. 371 st. 1). -/
  barredToCitizens : Bool
  /-- Prosecution is barred by lapse of time (KZ čl. 15: five years for this offence). -/
  timeBarred : Bool
  /-- An amnesty enacted by the Parliament of the Federation covers the act (KZ čl. 122 st. 2). -/
  federalAmnesty : Bool

/-- Whether the holder is prosecuted before the court. With enough evidence prosecution means an indictment (ZKP
čl. 241 st. 1: "pripremit će i uputiti optužnicu"), so it is not met by an investigation that stops short of it. -/
inductive Course where
  | prosecuted
  | leftAlone
  deriving DecidableEq

/-- Čl. 90 st. 3 with st. 1 and čl. 2, limited to those who did report in time (the words "osoba iz stavka (1)" may
reach further). The cantonal law lays down no misdemeanour for holding a category A weapon (čl. 79 to 84 fine
categories B, C and D), so for it "sudski postupak" can only be the criminal one. -/
def canton : Norm Holder Course where
  source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
              gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21",
              article := "čl. 90 st. 3" }
  enacted := 20170418
  scope := fun s => s.prohibited = true ∧ s.exemptMember = false ∧ s.inCanton = true ∧ s.reportedInTime = true
  deontic := .duty fun _ c => c = .leftAlone

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, \
53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- Evidence of the offence (ZKP čl. 18). -/
def evidence : OpenTerm Holder :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := zkp "čl. 18",
    decidedBy := "the prosecutor, then the court that rules on the indictment",
    why := "whether what was gathered is evidence of an offence is weighed in each case" }

def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, \
59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- ZKP čl. 18: "Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako
zakonom nije drugačije propisano."

* The offence: KZ čl. 371 st. 1. St. 3 lets the court punish more lightly whoever hands the things in; it does not free
  from prosecution.
* `yields`: 'zakonom' for an offence of the Federation's code is a law that may free from its prosecution. KZ čl. 122
  st. 1 calls "oslobođenje od krivičnog gonjenja" an amnesty, st. 3 has it given by law, and st. 2 gives it to
  "Parlament Federacije" for the offences of the Federation's laws, to the canton's assembly only for offences "propisana
  zakonom kantona". So a law of a canton is not one of them. -/
def prosecute : Norm Holder Course where
  source := zkp "čl. 18"
  enacted := 20030801
  scope := fun s => s.unauthorised = true ∧ s.barredToCitizens = true ∧ evidence.Holds s
  exceptions := [⟨kz "čl. 15 st. 1", fun s => s.timeBarred = true⟩,
                 ⟨kz "čl. 122 st. 2", fun s => s.federalAmnesty = true⟩]
  yields := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ src.jurisdiction = .state)
  deontic := .duty fun _ c => c = .prosecuted

/-- A resident of the canton who had kept an automatic rifle without authority reported it in April 2022, within the
five years; the police took it over and wrote a receipt. The five years of KZ čl. 15 run from the end of the holding,
and no amnesty of the Federation covers it. -/
def witness : Holder :=
  { prohibited := true, exemptMember := false, inCanton := true, reportedInTime := true, unauthorised := true,
    barredToCitizens := true, timeBarred := false, federalAmnesty := false }

theorem prosecute_applies (h : Determined [evidence] witness) : prosecute.applies witness := by
  refine ⟨⟨rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩
  intro e he
  simp only [prosecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- In the witness case the canton forbids the proceedings the prosecutor must bring. The clause of čl. 18 does not give
way to the cantonal law, and no other rule orders laws of two legal orders. -/
theorem conflict (he : Determined [evidence] witness) : GenuineConflict canton prosecute := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [canton, witness]), prosecute_applies he, ?_⟩,
    unsettled_of_order_ne (by simp [canton, prosecute, zkp]) (fun h => h) (by simp [canton, prosecute])⟩
  intro c h
  have h1 : c = .leftAlone := h.1
  have h2 : c = .prosecuted := h.2
  rw [h1] at h2; cases h2

/-- Reading not taken: 'zakonom' in čl. 18 is any law, a canton's too, whatever KZ čl. 122 st. 2 says. -/
def prosecuteAnyLaw : Norm Holder Course := { prosecute with yields := fun src => src.rank = .law }

/-- Control: on that reading čl. 18 itself makes room for čl. 90 st. 3 and the pair is settled. -/
theorem settled_if_any_law : Settled canton prosecuteAnyLaw := by
  refine ⟨⟨.express, rfl, Or.inl (by simp [prosecuteAnyLaw, canton])⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, prosecuteAnyLaw, prosecute, zkp, canton])
  | posterior => exact absurd h.1 (by simp [SameOrder, prosecuteAnyLaw, prosecute, zkp, canton])
  | superior => simp [PrevailsBy, SameOrder, StateConstitutionOver, prosecuteAnyLaw, prosecute, zkp, canton] at h
  | express => simp [PrevailsBy, SameOrder, prosecuteAnyLaw, prosecute, zkp, canton] at h

/-- Reading not taken: "sudski postupak" means misdemeanour proceedings only. -/
def cantonMisdemeanourOnly : Norm Holder Course := { canton with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides, but for category A weapons st. 3 would then say nothing. -/
theorem no_conflict_if_misdemeanour_only : ¬ GenuineConflict cantonMisdemeanourOnly prosecute := by
  intro ⟨_, hg, _⟩
  exact hg.2.2 .prosecuted ⟨trivial, rfl⟩

/-- Control: an amnesty of the Federation's Parliament, or lapse of time, removes the case. -/
theorem no_conflict_if_amnesty_or_barred {s : Holder} (h : s.timeBarred = true ∨ s.federalAmnesty = true) :
    ¬ GenuineConflictAt canton prosecute s := by
  apply not_genuine_of_defeated
  right
  cases h with
  | inl h => exact ⟨⟨kz "čl. 15 st. 1", fun s => s.timeBarred = true⟩, by simp [prosecute], h⟩
  | inr h => exact ⟨⟨kz "čl. 122 st. 2", fun s => s.federalAmnesty = true⟩, by simp [prosecute], h⟩

end BihLaw.Findings.Bih2880CrossCheck
