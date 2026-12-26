import BihLaw.Defeasible

/-!
# BIH-2039, cross-check (MH-1806)

Second formalization, written without reading `BihLaw.Findings.Bih2039` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1806 and the text in `corpus/`.

**The law** (Zakon o obrazovanju odraslih u Brčko distriktu BiH). Čl. 57 on who bears the costs of the programmes:
* st. 1: for adults' *primary* education, the budget, the employment institute, employers, individuals and others;
* st. 2: for registered unemployed persons with at most the fourth degree, sent to training by the employment institute, the
  institute bears them;
* st. 3: "Za sticanje ostalih vidova obrazovanja i osposobljavanja odraslih troškove obrazovanja snose polaznici programa
  obrazovanja, poslodavci, zavod, odnosno službe za zapošljavanje ili druga zainteresovana pravna i fizička lica.";
* st. 4: "Lica mlađa od 18 godina ne mogu biti nosioci troškova programa obrazovanja izuzev u slučajevima propisanim ovim
  zakonom."
Čl. 9 st. 2 b): formal education of adults includes the programme 'za sticanje srednjeg obrazovanja', one of the 'ostali
vidovi'. Čl. 2 p): adults are persons over 15 who have not finished primary school, or over 17 'koja se obrazuju'. Čl. 50
st. 2 j) and čl. 51 st. 2 c) let the organizer set tuition for the participant; čl. 59, the price of the programme. Čl. 58
st. 2: the budget *may* cover adults' secondary education; it need not.

**The Statute** (Statut Brčko distrikta BiH). Čl. 15 st. 1: "Svako lice u Distriktu ima jednako pravo na obrazovanje bez
diskriminacije. … Srednjoškolsko obrazovanje je besplatno, i može biti obavezno ukoliko je to predviđeno zakonima
Distrikta." No condition of age or of the form of schooling. Adults' secondary education is secondary education: the adult
education law calls it an equal part of the education system (čl. 2 o), it is carried out in the schools of the regular
system too (čl. 9 st. 4, čl. 13 st. 2 a), its certificates have the same force (čl. 54 st. 2), and the Zakon o obrazovanju u
osnovnim i srednjim školama čl. 12 st. 2 says adults may acquire 'osnovno i srednje obrazovanje'. St. 2 leaves private
schools to the law, so the rule is taken here for public schools only, and only for the programme by which a person acquires
secondary education, not for retraining, further qualification or training (čl. 9 st. 2 d to g).

A reading by which the Statute means only the regular schooling of the young would remove the collision; its words
('svako lice') do not carry that limit.
-/

namespace BihLaw.Findings.Bih2039CrossCheck

open BihLaw

/-- The programmes of formal adult education (čl. 9 st. 2). -/
inductive Programme where
  | primary
  | secondary
  | higher
  /-- 'dokvalifikacija', 'prekvalifikacija', 'usavršavanje', 'osposobljavanje' (d to g) -/
  | training
  deriving DecidableEq, Repr

/-- A participant in a programme of formal adult education in the District. -/
structure Situation where
  programme : Programme
  /-- full years of age -/
  age : Nat
  /-- the organizer is a public school of the District (čl. 9 st. 1, čl. 13 st. 2 a) -/
  publicSchool : Bool
  /-- registered as unemployed, at most the fourth degree, sent to the training by the employment institute (čl. 57 st. 2) -/
  sentByInstitute : Bool
  deriving DecidableEq, Repr

/-- Who bears the costs of the education. -/
inductive Payer where
  | participant
  | employer
  | employmentInstitute
  | budget
  | other
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 50/18"
    article }

/-- Čl. 57 st. 2: the employment institute bears the costs of those it sends. -/
def sentByInstituteException : Exception Situation where
  source := lawSource "čl. 57 st. 2"
  holds s := s.sentByInstitute = true

/-- Čl. 57 st. 4: a person under 18 cannot bear the costs (the law lays down no case to the contrary for secondary
education). It takes the case out of the permission to charge the participant, the only part of st. 3 at issue. -/
def minorException : Exception Situation where
  source := lawSource "čl. 57 st. 4"
  holds s := s.age < 18

/-- Čl. 57 st. 3 with čl. 9 st. 2 and čl. 2 p): an adult (over 17) in any programme but primary education. The costs may be
borne by the participant, an employer, the employment institute or another interested person. -/
def participantsMayBeCharged : Norm Situation Payer where
  source := lawSource "čl. 57 st. 3; čl. 9 st. 2 tač. b"
  scope s := 17 ≤ s.age ∧ s.programme ≠ .primary
  exceptions := [sentByInstituteException, minorException]
  deontic := .permission fun _ c => c ≠ .budget

/-- Čl. 15 st. 1: 'svako lice u Distriktu', secondary education, in a public school (st. 2). It is free: the person educated
does not bear its costs. Who else does is left open. -/
def secondaryFree : Norm Situation Payer where
  source :=
    { jurisdiction := .brcko, rank := .constitution
      act := "Statut Brčko distrikta Bosne i Hercegovine"
      gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
      article := "čl. 15 st. 1" }
  scope s := s.programme = .secondary ∧ s.publicSchool = true
  deontic := .duty fun _ c => c ≠ .participant

/-- A person of 30 with primary school only takes the secondary education programme for adults at a public secondary school
in Brčko; the employment institute did not send them. -/
def witness : Situation := ⟨.secondary, 30, true, false⟩

theorem law_applies : participantsMayBeCharged.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ he =>
    cases he with
    | head => intro h; exact absurd (show (30 : Nat) < 18 from h) (by decide)
    | tail _ he => cases he

theorem statute_applies : secondaryFree.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- Čl. 57 st. 3 lets the costs of the programme of `witness` be put on the participant; the Statute makes the same
secondary education free. The law is below the Statute, and neither text gives way to the other. -/
theorem conflict : GenuineConflict participantsMayBeCharged secondaryFree :=
  ⟨witness, ⟨law_applies, statute_applies, .participant, by decide, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Statute, the higher act, is the one to apply. -/
theorem statute_prevails : Prevails secondaryFree participantsMayBeCharged witness :=
  (superior_beats_posterior (a := secondaryFree) (b := participantsMayBeCharged) rfl (by decide) (fun h => h) (fun h => h) statute_applies law_applies).2

/-- The collision is only about secondary education: the Statute is silent on the other programmes of st. 3. -/
theorem no_collision_other_programmes {s : Situation} (h : s.programme ≠ .secondary) :
    ¬ Collide participantsMayBeCharged secondaryFree s :=
  fun hc => h hc.2.1.1.1

/-- Nobody under 18, and nobody the institute sends, may be charged: no collision there. -/
theorem no_collision_if_excepted {s : Situation} (h : s.sentByInstitute = true ∨ s.age < 18) :
    ¬ Collide participantsMayBeCharged secondaryFree s := by
  apply not_collide_of_defeated_left
  cases h with
  | inl h => exact ⟨sentByInstituteException, List.Mem.head _, h⟩
  | inr h => exact ⟨minorException, List.Mem.tail _ (List.Mem.head _), h⟩

end BihLaw.Findings.Bih2039CrossCheck
