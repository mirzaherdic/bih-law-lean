import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2287: prosecution of a minister of Hercegovačko-neretvanski kanton for an act in office: the prosecutor must prosecute, and earlier procedural bars are out of force (FBiH Zakon o krivičnom postupku čl. 18; Zakon o imunitetu čl. 5, 8) vs no prosecution without the Assembly's prior approval (Ustav HNK čl. 53)

Formalized in MH-1718.

FBiH Zakon o krivičnom postupku (ZKP, in force 1. 8. 2003, čl. 459):
* čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije drugačije propisano.'
* čl. 223: 'Kad je zakonom, odnosno drugim općim aktom donesenim na osnovu Ustava ili zakona, propisano da je za krivično gonjenje pojedinih osoba
  potrebno prethodno odobrenje nadležnog državnog organa, tužitelj ne može pokrenuti, odnosno nastaviti istragu niti podići optužnicu ako ne podnese
  dokaz da je odobrenje dato.'

Zakon o imunitetu Federacije BiH (19/03, published 13. 5. 2003):
* čl. 3 st. 1: members of the legislatures, cantonal ones too, are not criminally or civilly liable for acts within their duties there. St. 2: 'članovi
  kantonalnih vlada, neće biti građanski odgovorni', so for them civil liability only.
* čl. 5: 'Osim ako nije drugačije predviđeno ovim zakonom, krivični i parnični postupak protiv osoba navedenih u članu 3. ovog zakona vodi se prema važećem
  Zakonu o krivičnom i Zakonu o parničnom postupku.'
* čl. 8: 'Na dan stupanja na snagu ovog zakona, stavljaju se van snage prethodne proceduralne zabrane krivičnog gonjenja ili pokretanja parničnog postupka
  protiv onih osoba koje su inače imale pravo na imunitet.'

Ustav Hercegovačko-neretvanskog kantona čl. 53 (text of 1996, touched by no amendment): 'Guverner i zamjenik guvernera, predsjednik i zamjenik predsjednika
Skupštine, predsjednik i zamjenik predsjednika Vlade, ministri i njihovi zamjenici ne mogu biti krivično gonjeni niti odgovorni u građanskom postupku za bilo
koju radnju učinjenu u vršenju svoje funkcije bez prethodnog odobrenja Skupštine Kantona.'

**The reading that decides.** Does ZKP čl. 223 still take in the approval of čl. 53? The two federal provisions leave three readings (`Reading`).
* `endedForFederation` (main theorem). Čl. 8 has ended the approval as far as the law of the Federation goes. Čl. 223 prescribes no approval itself; it gives
  effect to one prescribed elsewhere, and this one the federal legislator had put out of force before the ZKP began to apply. Čl. 53 is just what čl. 8 names:
  an earlier bar to prosecution, procedural because an approval lifts it, for persons with a right to immunity. Before the law on immunity such immunity was
  regulated only by the Constitution of the Federation and the constitutions of the cantons (Constitutional Court of BiH, U 24/03, para. 62), so a čl. 8 that
  did not reach those constitutions would have had next to nothing to end. A law of the Federation cannot delete a provision of a canton's constitution, so
  čl. 53 still stands in the canton's own order and still forbids (as in BIH-1861).
* `stillPrescribed`. Čl. 223 speaks of any approval that 'je … propisano' by a general act based on the Constitution; čl. 53 is printed and unrepealed, the ZKP
  is the later law and makes no exception, and čl. 5 itself sends to the ZKP. Then the federal law gives way itself: `no_collision_if_223_applies`.
* `deleted`. Čl. 8 has ended čl. 53 altogether: nothing is left to collide, `no_collision_if_deleted`.
The text does not exclude the second reading, so the finding says that it rests on the first.

Modelling choices.
* **'osim ako zakonom nije drugačije propisano'** (čl. 18) is a clause that yields to laws. A canton's constitution is no 'zakon'; if it counted as one, the pair
  would be settled for čl. 53 (`settled_if_constitution_is_law`). Čl. 3 st. 1 of the law on immunity and the other statutory bars (limitation,
  amnesty) are exceptions.
* **Members of the Government only.** For the president of the Assembly čl. 3 st. 1 excludes criminal liability, so the witness is a minister.
* **The approval was asked for and refused.** So the prosecutor cannot honour both by first asking.
* **Civil liability** is left out: čl. 3 st. 2 excludes it for acts in office, and both texts can be honoured.
* **Priority.** Two legal orders (`unsettled_of_order_ne`). Čl. 8 names the norm to apply; across legal orders that settles nothing.
-/

namespace BihLaw.Findings.Bih2287

/-- The office held when the act was done. -/
inductive Office where
  /-- 'Guverner i zamjenik guvernera'. -/
  | governor
  /-- 'predsjednik i zamjenik predsjednika Skupštine'. -/
  | assemblyLeadership
  /-- 'predsjednik i zamjenik predsjednika Vlade, ministri i njihovi zamjenici'. -/
  | government
  /-- None of the offices of čl. 53. -/
  | other
  deriving Repr, DecidableEq

/-- What the Assembly did about an approval. -/
inductive Approval where
  | given
  | refused
  | undecided
  deriving Repr, DecidableEq

/-- An offence with which the prosecutor of the canton deals under the law of the Federation. -/
structure Case where
  office : Office
  /-- 'radnja učinjena u vršenju svoje funkcije' (čl. 53); for the Assembly's leadership also 'u okviru njihovih dužnosti' (law on immunity, čl. 3 st. 1). -/
  inOffice : Bool
  /-- 'prethodno odobrenje Skupštine Kantona'. -/
  approval : Approval
  /-- Another provision of a law excludes the prosecution (limitation, amnesty, pardon: ZKP čl. 231 st. 3). -/
  otherBar : Bool
  deriving Repr

inductive Conduct where
  /-- The prosecutor undertakes the prosecution: opens an investigation, indicts. -/
  | prosecute
  | refrain
  deriving Repr, DecidableEq

/-- What čl. 8 of the law on immunity did to the approval of čl. 53 (see the header). -/
inductive Reading where
  | endedForFederation
  | stillPrescribed
  | deleted
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := article }

def immunitySource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o imunitetu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03",
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04; Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)",
    article := article }

/-- Whether there is evidence of an offence is for the prosecutor to judge. -/
def evidence : OpenTerm Case :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- The case čl. 53 describes: one of its offices, an act in office, no approval of the Assembly. -/
def unapproved (s : Case) : Prop :=
  s.office ≠ .other ∧ s.inOffice = true ∧ s.approval ≠ .given

/-! ## The federal norm -/

/-- Law on immunity čl. 3 st. 1: deputies are not criminally liable for acts within their duties in the Assembly. -/
def legislatorsImmunity : Exception Case :=
  { source := immunitySource "čl. 3 st. 1", holds := fun s => s.office = .assemblyLeadership ∧ s.inOffice = true }

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon and other circumstances that exclude prosecution. -/
def statutoryBar : Exception Case :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- ZKP čl. 223: no investigation or indictment while a prescribed approval is missing. It meets the approval of čl. 53 only on the reading that the
approval is still prescribed for the prosecutor after čl. 8 of the law on immunity. -/
def missingApproval (r : Reading) : Exception Case :=
  { source := procedureSource "čl. 223", holds := fun s => r = .stillPrescribed ∧ unapproved s }

/-- ZKP čl. 18 (quoted above), which čl. 5 of the law on immunity applies to members of cantonal governments. Condition encoded: evidence of an offence.
It yields to laws ('osim ako zakonom nije drugačije propisano'). -/
def mustProsecute (r : Reading) : Norm Case Conduct :=
  { source := procedureSource "čl. 18"
    enacted := 20030801
    scope := fun s => evidence.Holds s
    exceptions := [legislatorsImmunity, statutoryBar, missingApproval r]
    yields := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .prosecute }

/-! ## The canton's Constitution -/

/-- Čl. 8 of the law on immunity, read as deleting čl. 53 itself. -/
def deletion (r : Reading) : Exception Case :=
  { source := immunitySource "čl. 8", holds := fun _ => r = .deleted }

/-- Ustav HNK čl. 53 (quoted above). Conditions encoded: one of the offices named, an act done in office, no approval of the Assembly. -/
def approvalNeeded (r : Reading) : Norm Case Conduct :=
  { source := constitutionSource "čl. 53"
    enacted := 19961223
    scope := unapproved
    exceptions := [deletion r]
    deontic := .duty fun _ c => c = .refrain }

/-! ## The conflict -/

/-- A minister of the canton knowingly signed an unlawful decision of the ministry that gave public money to a relative's firm. The prosecutor has the
evidence and asked the Assembly for its approval; the Assembly refused. Neither limitation nor amnesty applies. -/
def witness : Case :=
  { office := .government, inOffice := true, approval := .refused, otherBar := false }

theorem federal_applies (h : Determined [evidence] witness) : (mustProsecute .endedForFederation).applies witness := by
  refine ⟨h _ (List.mem_singleton.2 rfl), ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · intro hc; exact absurd hc.1 (by decide)
  · intro hc; exact absurd (show witness.otherBar = true from hc) (by decide)
  · intro hc; exact absurd hc.1 (by decide)

theorem cantonal_applies : (approvalNeeded .endedForFederation).applies witness := by
  refine ⟨⟨by decide, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [approvalNeeded, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact absurd (show Reading.endedForFederation = .deleted from hc) (by decide)

theorem unsettled : ¬ Settled (mustProsecute .endedForFederation) (approvalNeeded .endedForFederation) ∧
    ¬ Settled (approvalNeeded .endedForFederation) (mustProsecute .endedForFederation) :=
  unsettled_of_order_ne (by decide) (fun h => absurd (show Rank.constitution = Rank.law from h) (by decide)) (fun h => h)

/-- The minister of `witness` acted in office, as a member of the Government, and the Assembly refused its approval: Ustav HNK čl. 53 forbids the prosecution.
There is evidence of an offence, the law on immunity protects a minister from civil liability only, and its čl. 8 has ended the approval for the federal
prosecutor: ZKP čl. 18 orders the prosecution. No conduct honours both. Rests on the reading `endedForFederation`. -/
theorem conflict (h : Determined [evidence] witness) :
    GenuineConflict (mustProsecute .endedForFederation) (approvalNeeded .endedForFederation) := by
  refine ⟨witness, ⟨federal_applies h, cantonal_applies, ?_⟩, unsettled⟩
  intro c hc
  have h1 : c = Conduct.prosecute := hc.1
  have h2 : c = Conduct.refrain := hc.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-! ## Controls: the other readings -/

/-- If the approval is still 'propisano' in the sense of ZKP čl. 223, the federal law itself stops the prosecutor wherever čl. 53 does: no conflict. -/
theorem no_collision_if_223_applies :
    ¬ GenuineConflict (mustProsecute .stillPrescribed) (approvalNeeded .stillPrescribed) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 (missingApproval .stillPrescribed) (by simp [mustProsecute]) ⟨rfl, hb.1⟩

/-- If čl. 8 deleted čl. 53 itself, nothing is left to collide. -/
theorem no_collision_if_deleted : ¬ GenuineConflict (mustProsecute .deleted) (approvalNeeded .deleted) := by
  rintro ⟨s, ⟨_, hb, _⟩, _⟩
  exact hb.2 (deletion .deleted) (by simp [approvalNeeded]) rfl

/-- If 'zakonom' in ZKP čl. 18 took in a canton's constitution, the duty would yield to čl. 53 and the pair would be settled. -/
theorem settled_if_constitution_is_law :
    Settled (approvalNeeded .endedForFederation)
      { mustProsecute .endedForFederation with yields := fun src => src.rank = .law ∨ src.rank = .constitution } := by
  refine ⟨⟨.express, rfl, Or.inl (Or.inr rfl)⟩, ?_⟩
  have order : Jurisdiction.fbih ≠ .canton "Hercegovačko-neretvanski" := by decide
  intro β hβ
  cases β with
  | specialis => exact order hβ.1
  | posterior => exact order hβ.1
  | superior =>
    rcases hβ.1 with h | h | h
    · exact order h.1
    · exact absurd h.1 (by decide)
    · exact (h : False)
  | express =>
    rcases hβ with h | h
    · exact h
    · exact order h.2.1

/-! ## Controls: the edges of the pair -/

/-- With the Assembly's approval nothing collides. -/
theorem no_collision_approved (r : Reading) (s : Case) (h : s.approval = .given) : ¬ Collide (mustProsecute r) (approvalNeeded r) s :=
  fun hc => hc.2.1.1.2.2 h

/-- Nor for an act outside the office. -/
theorem no_collision_private (r : Reading) (s : Case) (h : s.inOffice = false) : ¬ Collide (mustProsecute r) (approvalNeeded r) s := by
  intro hc
  have := hc.2.1.1.2.1
  rw [h] at this
  cases this

/-- Nor for the president of the Assembly: for acts in office čl. 3 st. 1 of the law on immunity excludes criminal liability. -/
theorem no_collision_assembly (r : Reading) (s : Case) (h : s.office = .assemblyLeadership) :
    ¬ Collide (mustProsecute r) (approvalNeeded r) s :=
  fun hc => hc.1.2 legislatorsImmunity (by simp [mustProsecute]) ⟨h, hc.2.1.1.2.1⟩

end BihLaw.Findings.Bih2287
