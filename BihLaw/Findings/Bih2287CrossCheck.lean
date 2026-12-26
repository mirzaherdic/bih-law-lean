import BihLaw.Defeasible

/-!
# BIH-2287, cross-check (MH-2108)

Second formalization, written from the claim and the articles in `corpus/` only.

An act done in office by a minister of Hercegovačko-neretvanski kanton is, on the evidence, a criminal offence.
The FBiH criminal procedure law orders the prosecutor to prosecute (čl. 18). The canton's constitution forbids the
prosecution without the prior approval of the Assembly (čl. 53).

The criminal procedure law has a rule of its own on such approvals (čl. 223), which the claim does not name: where a law or
another general act issued on the basis of the Constitution or a law requires one, the prosecutor may not proceed
without it. So the pair collides only because the FBiH law on immunity (čl. 8) put the earlier procedural bars out of
force. `conflict` proves the collision with čl. 8 read so; `no_conflict_if_bar_not_lifted` proves that nothing
collides if čl. 8 does not reach čl. 53 of the cantonal constitution. The text leaves that open, so the finding stays a
candidate (outcome of the comparison, in its `explanation`).
-/

namespace BihLaw.Findings.Bih2287CrossCheck

/-- The offices čl. 53 of the constitution of the canton lists, and everyone else. -/
inductive Office where
  | governor
  | deputyGovernor
  | assemblyPresident
  | assemblyDeputyPresident
  | primeMinister
  | deputyPrimeMinister
  | minister
  | deputyMinister
  | other
  deriving DecidableEq

/-- Where the Assembly's approval stands. -/
inductive Approval where
  | notAsked
  | refused
  | given
  deriving DecidableEq

structure Situation where
  office : Office
  /-- 'radnju učinjenu u vršenju svoje funkcije' (čl. 53). -/
  actInOffice : Bool
  /-- A law, other than by a prior approval, provides otherwise: immunity given to a witness (ZKP čl. 98), of a
  foreigner (čl. 222), amnesty, pardon or limitation (čl. 231 st. 3). -/
  lawProvidesOtherwise : Bool
  approval : Approval

/-- What the prosecutor does: `true` = undertakes the criminal prosecution. -/
abbrev Conduct := Bool

/-- Ustav HNK čl. 53 requires the Assembly's prior approval for this prosecution. -/
def approvalRequired (s : Situation) : Prop :=
  s.office ≠ .other ∧ s.actInOffice = true

/-- Zakon o imunitetu čl. 3 st. 2: 'članovi kantonalnih vlada'. By Ustav HNK čl. 48 st. 1 the Government 'sastoji se od
predsjednika, zamjenika predsjednika i ministara'. -/
def cantonalGovernment (s : Situation) : Prop :=
  s.office = .primeMinister ∨ s.office = .deputyPrimeMinister ∨ s.office = .minister

/-- Ustav HNK čl. 90: in force on the day of its adoption, 23. 12. 1996. No amendment touched čl. 53. -/
def requirementSince : Nat := 19961223

/-- Zakon o imunitetu, published 13. 5. 2003, in force 'odmah' (čl. 9). -/
def immunityLawPublished : Nat := 20030513

/-- Zakon o imunitetu čl. 8: 'Na dan stupanja na snagu ovog zakona, stavljaju se van snage prethodne proceduralne zabrane
krivičnog gonjenja ili pokretanja parničnog postupka protiv onih osoba koje su inače imale pravo na imunitet.'
Encoded: the person is one the law covers (čl. 3), and the bar is earlier than the law. -/
def barLifted (s : Situation) : Prop :=
  cantonalGovernment s ∧ requirementSince < immunityLawPublished

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := article }

/-- The condition of ZKP čl. 18. The blind version (commit 4b48e5b79) had it as a plain `Bool`; made an open term after the
comparison with the first module, as `docs/method/formalizing.md` requires. -/
def evidenceOfOffence : OpenTerm Situation :=
  { term := "postoje dokazi da je učinjeno krivično djelo"
    source := zkpSource "čl. 18"
    decidedBy := "the prosecutor, then the court that confirms the indictment"
    why := "whether the evidence shows an offence is weighed in each case" }

/-- ZKP čl. 18: '… osim ako zakonom nije drugačije propisano.' -/
def otherwiseByLaw : Exception Situation :=
  { source := zkpSource "čl. 18", holds := fun s => s.lawProvidesOtherwise = true }

/-- ZKP čl. 223: 'Kad je zakonom, odnosno drugim općim aktom donesenim na osnovu Ustava ili zakona, propisano da je za
krivično gonjenje pojedinih osoba potrebno prethodno odobrenje nadležnog državnog organa, tužitelj ne može pokrenuti,
odnosno nastaviti istragu niti podići optužnicu ako ne podnese dokaz da je odobrenje dato.' `inForce` says when the
requirement of čl. 53 still counts as laid down for the prosecutor. The constitution of a canton is read as an act
on the basis of the Constitution of the Federation (its čl. V.4). -/
def approvalMissing (inForce : Situation → Prop) : Exception Situation :=
  { source := zkpSource "čl. 223"
    holds := fun s => approvalRequired s ∧ s.approval ≠ .given ∧ inForce s }

/-- ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako
zakonom nije drugačije propisano.' By Zakon o imunitetu čl. 5 proceedings against members of cantonal governments follow
this law. The two exceptions are kept apart from the scope. The clause 'zakonom' is no `yields` towards the cantonal
constitution: it speaks of laws, and approvals required by other acts have their own rule in čl. 223. -/
def mustProsecute (inForce : Situation → Prop) : Norm Situation Conduct :=
  { source := zkpSource "čl. 18"
    scope := fun s => evidenceOfOffence.Holds s
    exceptions := [otherwiseByLaw, approvalMissing inForce]
    deontic := .duty fun _ c => c = true }

/-- Ustav HNK čl. 53: 'Guverner i zamjenik guvernera, predsjednik i zamjenik predsjednika Skupštine, predsjednik i zamjenik
predsjednika Vlade, ministri i njihovi zamjenici ne mogu biti krivično gonjeni niti odgovorni u građanskom postupku za bilo
koju radnju učinjenu u vršenju svoje funkcije bez prethodnog odobrenja Skupštine Kantona.' -/
def noProsecutionWithoutApproval : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski"
        rank := .constitution
        act := "Ustav Hercegovačko-neretvanskog kantona"
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
        article := "čl. 53" }
    enacted := requirementSince
    scope := fun s => approvalRequired s ∧ s.approval ≠ .given
    deontic := .duty fun _ c => c = false }

/-- A minister, an act in office, no law providing otherwise, and an Assembly that was asked and
refused, so that no order of steps meets both norms. -/
def witness : Situation :=
  { office := .minister
    actInOffice := true
    lawProvidesOtherwise := false
    approval := .refused }

/-- With čl. 8 of the law on immunity applied to čl. 53. In the witness situation, on evidence of an offence, čl. 18 orders the prosecution: a minister is
a member of the cantonal government, the bar is of 1996, so čl. 8 put it out of force and čl. 223 finds no requirement.
Čl. 53 still stands in the constitution of the canton and forbids the prosecution, because the Assembly refused.
The norms belong to two legal orders and neither yields, so no reconciling rule settles them. -/
theorem conflict (h : Determined [evidenceOfOffence] witness) :
    GenuineConflict (mustProsecute fun s => ¬ barLifted s) noProsecutionWithoutApproval := by
  refine ⟨witness, ⟨⟨h _ (List.mem_singleton.2 rfl), ?_⟩, ⟨⟨⟨?_, rfl⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [otherwiseByLaw, witness]
    · intro h
      exact h.2.2 ⟨Or.inr (Or.inr rfl), by decide⟩
  · simp [witness]
  · simp [witness]
  · intro e he
    cases he
  · intro c h
    exact Bool.noConfusion (h.1.symm.trans h.2)
  · exact unsettled_of_order_ne (by simp [mustProsecute, noProsecutionWithoutApproval, zkpSource]) (fun h => h) (fun h => h)

/-- The other reading: čl. 8 of the law on immunity does not reach the constitution of the canton (or cannot put it out of
force). Then čl. 223 of the criminal procedure law itself makes the prosecutor wait for the approval of čl. 53, and the two
norms collide in no situation. -/
theorem no_conflict_if_bar_not_lifted :
    ¬ GenuineConflict (mustProsecute fun _ => True) noProsecutionWithoutApproval := by
  intro ⟨s, hg⟩
  have hb := hg.1.2.1.1
  exact not_genuine_of_defeated
    (Or.inl ⟨approvalMissing fun _ => True, by simp [mustProsecute], hb.1, hb.2, trivial⟩) hg

end BihLaw.Findings.Bih2287CrossCheck
