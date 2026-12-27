import BihLaw.Defeasible

/-!
# BIH-0010, blind cross-check (MH-2572)

Independent second formalization, from the claim and the corpus text only. Čl. 209 st. 2 of the Brčko law on administrative procedure allows an
appeal against every first-instance decision where a law excludes an administrative dispute; st. 3 allows none against first-instance acts of the
Assembly, the Government and the Mayor. The Brčko law on administrative disputes (čl. 9 st. 1 tač. 3) excludes the dispute in matters the
Assembly decides directly under its powers in the Statute, so the two paragraphs do meet.
-/

namespace BihLaw.Findings.Bih0010CrossCheck

/-- The Zakon o upravnom postupku Brčko distrikta, at the article given. -/
def zup (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19"
    article }

/-- Who made the decision. Čl. 17 st. 1: 'Organ, u smislu ovog zakona, podrazumijeva organe javne uprave, Skupštinu Brčko distrikta Bosne i
Hercegovine i institucije koje imaju javna ovlašćenja, koji rješavaju u upravnim stvarima.' -/
inductive Issuer where
  | assembly
  | government
  | mayor
  /-- a department or another body of the administration -/
  | department
  /-- an institution with public powers -/
  | institution
  deriving DecidableEq

/-- A decision in an administrative matter, and a party who wants to appeal against it. That the law applies (an administrative matter, čl. 1) and
that the party has standing (čl. 208 st. 1) is common to both paragraphs and is part of the situation type. -/
structure Situation where
  issuer : Issuer
  firstInstance : Bool
  /-- Zakon o upravnim sporovima čl. 9 st. 1 tač. 1: 'u stvarima u kojima je sudska zaštita osigurana van upravnog spora' -/
  otherCourtProtection : Bool
  /-- the same, tač. 2: 'o kojima se po izričitoj odredbi zakona ne može voditi upravni spor' -/
  expresslyExcluded : Bool
  /-- the same, st. 2: in the matters of tač. 2 the body went beyond its competence, and the dispute is open after all -/
  beyondCompetence : Bool
  /-- the matter is decided 'neposredno na osnovu statutarnih ovlaštenja' (tač. 3, for the Assembly only) -/
  directlyUnderStatute : Bool

/-- 'zakonom isključena mogućnost upravnog spora': Zakon o upravnim sporovima Brčko distrikta (4/00, 1/01) čl. 9. -/
def DisputeExcluded (s : Situation) : Prop :=
  s.otherCourtProtection = true ∨
    (s.expresslyExcluded = true ∧ s.beyondCompetence = false) ∨
    (s.issuer = .assembly ∧ s.directlyUnderStatute = true)

/-- 'Skupštine Distrikta, Vlade Distrikta i gradonačelnika' -/
def HighBody (s : Situation) : Prop := s.issuer = .assembly ∨ s.issuer = .government ∨ s.issuer = .mayor

/-- What the party does. -/
inductive Conduct where
  | appeals
  | doesNotAppeal
  deriving DecidableEq

/-- Čl. 209 st. 2: 'Žalba je dozvoljena protiv svake prvostepene odluke kada je zakonom isključena mogućnost upravnog spora.' -/
def appealAllowed : Norm Situation Conduct where
  source := zup "čl. 209 st. 2"
  scope s := s.firstInstance = true ∧ DisputeExcluded s
  deontic := .permission fun _ c => c = .appeals

/-- Čl. 209 st. 3: 'Protiv akata Skupštine Distrikta, Vlade Distrikta i gradonačelnika donesenih u prvom stepenu ne može se izjaviti žalba.' -/
def noAppeal : Norm Situation Conduct where
  source := zup "čl. 209 st. 3"
  scope s := s.firstInstance = true ∧ HighBody s
  deontic := .duty fun _ c => c ≠ .appeals

/-- The Assembly decides at first instance in an administrative matter, directly under its powers in the Statute. -/
def witness : Situation :=
  { issuer := .assembly, firstInstance := true, otherCourtProtection := false, expresslyExcluded := false
    beyondCompetence := false, directlyUnderStatute := true }

/-- A department decides and a law excludes the dispute: only st. 2. -/
def departmentCase : Situation :=
  { witness with issuer := .department, expresslyExcluded := true, directlyUnderStatute := false }

/-- The Mayor decides and the dispute is open: only st. 3 (and st. 1 gives the dispute at once). -/
def mayorCase : Situation := { witness with issuer := .mayor, directlyUnderStatute := false }

/-- Two paragraphs of one article whose conditions cross, neither with a clause on the other. -/
theorem unsettled : ¬ Settled appealAllowed noAppeal ∧ ¬ Settled noAppeal appealAllowed :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := departmentCase) (by simp [appealAllowed, departmentCase, witness, DisputeExcluded])
      (by simp [noAppeal, departmentCase, HighBody]))
    (not_moreSpecific_of (t := mayorCase) (by simp [noAppeal, mayorCase, witness, HighBody])
      (by simp [appealAllowed, mayorCase, witness, DisputeExcluded]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The Assembly's decision is of first instance and the law on administrative disputes (čl. 9 st. 1 tač. 3) excludes the dispute, so st. 2 allows
the appeal; it is an act of the Assembly of first instance, so st. 3 forbids it. -/
theorem conflict : GenuineConflict appealAllowed noAppeal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .appeals, rfl, ?_⟩, unsettled⟩
  · simp [appealAllowed, witness, DisputeExcluded]
  · simp [noAppeal, witness, HighBody]
  · exact fun h => h rfl

/-- Čl. 209 st. 2 read as part of the general right of čl. 208 st. 1, with its proviso 'ako ovim ili posebnim zakonom nije propisano da žalba nije
dopuštena'. St. 2 does not repeat the proviso and says 'svake'. -/
def withProviso : Norm Situation Conduct :=
  { appealAllowed with exceptions := [⟨zup "čl. 208 st. 1, čl. 209 st. 3", HighBody⟩] }

/-- Control: on that reading st. 3 is an exception of st. 2 and nothing collides; the Assembly's act has neither appeal nor dispute. -/
theorem no_conflict_with_proviso : ¬ GenuineConflict withProviso noAppeal := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) hb.1.2

/-- Čl. 209 st. 3 read as a rule for acts open to a dispute (st. 1), in line with čl. 11 st. 1: a law may exclude the appeal only 'ako se na drugi
način obezbijedi zaštita prava i zakonitosti'. St. 3 has no such words. -/
def onlyWithDispute : Norm Situation Conduct :=
  { noAppeal with exceptions := [⟨zup "čl. 11 st. 1, čl. 209 st. 2", DisputeExcluded⟩] }

/-- Control: on that reading st. 2 is an exception of st. 3 and nothing collides; the appeal is open. -/
theorem no_conflict_if_only_with_dispute : ¬ GenuineConflict appealAllowed onlyWithDispute := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1.2

/-! ## After the comparison

Added once `BihLaw.Findings.Bih0010` had been read; everything above is as committed before. -/

/-- The first module's witness: the Mayor rules where another court protection is secured. -/
def firstWitness : Situation := { witness with issuer := .mayor, directlyUnderStatute := false, otherCourtProtection := true }

/-- It collides here too. -/
theorem collides_on_first_witness : GenuineConflictAt appealAllowed noAppeal firstWitness := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .appeals, rfl, fun h => h rfl⟩, unsettled⟩
  · simp [appealAllowed, firstWitness, witness, DisputeExcluded]
  · simp [noAppeal, firstWitness, witness, HighBody]

/-- Čl. 208 st. 1: an appeal against a first-instance decision, unless this or a special law allows none (`excluded`). -/
def generalRight (excluded : Situation → Prop) (s : Situation) : Prop := s.firstInstance = true ∧ ¬ excluded s

/-- Why the proviso is not read into st. 2: with it, st. 2 would allow no appeal that čl. 208 st. 1 does not already allow. -/
theorem proviso_empties_st2 (s : Situation) (h : withProviso.applies s) : generalRight HighBody s :=
  ⟨h.1.1, h.2 _ (List.mem_singleton.2 rfl)⟩

end BihLaw.Findings.Bih0010CrossCheck
