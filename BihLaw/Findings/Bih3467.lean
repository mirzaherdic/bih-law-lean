import BihLaw.Findings.Bih3022

/-!
# BIH-3467: prosecution of a municipal councillor in Unsko-sanski kanton for an act in office: no criminal liability (Constitution of the canton čl. VI.9 st. 2) vs the prosecutor must prosecute, and the law on immunity does not name councillors (FBiH Zakon o krivičnom postupku čl. 18; Zakon o imunitetu čl. 3)

Formalized in MH-2422, of the kind of BIH-3022 (Srednjobosanski kanton) and BIH-3264 (Kanton 10), which concern ministers. `BihLaw.Findings.Bih3022` quotes ZKP čl. 18,
223 and 231 st. 3 and the law on immunity čl. 3, 5 and 8; its three readings (`Reading`) are used here.

Ustav Unsko-sanskog kantona čl. VI.9 (official consolidated text 1/04; not changed by 11/04):
* st. 1: 'Krivični postupak ili građanska parnica ne mogu biti pokrenuti protiv člana općinskog vijeća … zbog izraženog mišljenja i datog glasa u općinskom vijeću.'
* st. 2: 'Članovi općinskog vijeća ne podliježu krivično pravnoj ni građansko pravnoj odgovornosti za radnje koje čine u okviru svojih dužnosti u općinskom vijeću.'

Zakon o imunitetu Federacije BiH (19/03): čl. 2 'Ovim zakonom se utvrđuju osobe koje imaju pravo pozvati se na svoj imunitet u odbrani u krivičnom i parničnom
postupku …'. Čl. 3 names the members of the federal Parliament and of the cantonal legislatures, and the federal and cantonal executive. Municipal councillors
are not named. The federal Constitution and the law on local self-government (49/06) give them none either.

**What differs from ministers.** The law on immunity withholds a criminal immunity from ministers by name. About councillors it is silent; what stands against their
immunity is čl. 2, which says that this law determines who may invoke one. That is weaker, and it also bears on the readings:
* `federalLawKeepsItsRule` (main theorem). For the federal prosecutor a councillor may be prosecuted: no law of the Federation excepts councillors, and čl. 2 leaves
  the list of the immune to the law on immunity. Čl. VI.9 stands in the canton's own order and forbids.
* `excludingCircumstance`. Čl. VI.9 is one of the 'druge okolnosti koje isključuju krivično gonjenje' of ZKP čl. 231 st. 3, or, since it excludes the liability
  itself, there is no 'krivično djelo' in the sense of čl. 18. Then the federal law gives way itself (`no_conflict_if_excluding_circumstance`). Not taken: criminal
  offences and their exclusion are the matter of the Federation's Krivični zakon, and čl. 2 closes the list of the immune. The text does not exclude it.
* `deleted`. Čl. 8 of the law on immunity ended čl. VI.9 itself (`no_conflict_if_deleted`). Not taken: a law of the Federation does not delete a provision of a
  canton's constitution, and čl. 8 speaks of procedural bars, while čl. VI.9 st. 2 excludes the liability.

Modelling choices.
* **What compliance asks.** St. 2 excludes the liability and does not name the prosecutor. Who is not liable cannot lawfully be prosecuted to establish the
  liability, so the prosecutor honours it only by refraining. That is an inference from its words; st. 1 speaks of proceedings, but only for opinions and votes.
* **The act.** An opinion or a vote falls under st. 1 and is left out of the claim. The witness is another act within the duties: a false report of a council's
  commission. Whether an offence can be an act 'u okviru svojih dužnosti' is answered as for judges and ministers: an immunity that never met an offence would
  protect from nothing.
* **'osim ako zakonom nije drugačije propisano'** (čl. 18) yields to laws. If a canton's constitution counted as one, the pair would be settled for čl. VI.9
  (`settled_if_constitution_is_law`).
* **Civil liability** is left out: ZKP čl. 18 is about prosecution.
* **Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih3467

open BihLaw.Findings.Bih3022 (Conduct Reading procedureSource immunitySource)

/-- An offence with which the prosecutor deals under the law of the Federation. -/
structure Case where
  /-- The suspect is a 'član općinskog vijeća' in the canton. -/
  councillor : Bool
  /-- 'radnje koje čine u okviru svojih dužnosti u općinskom vijeću'. -/
  withinDuties : Bool
  /-- Limitation, amnesty, pardon (ZKP čl. 231 st. 3). -/
  otherBar : Bool
  deriving Repr, DecidableEq

/-- Whether there is evidence of an offence is for the prosecutor to judge. -/
def evidence : OpenTerm Case :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- The case čl. VI.9 st. 2 describes. -/
def Shielded (s : Case) : Prop := s.councillor = true ∧ s.withinDuties = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception Case :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- ZKP čl. 231 st. 3, 'druge okolnosti koje isključuju krivično gonjenje', on the reading that čl. VI.9 is one. -/
def shieldAsCircumstance (r : Reading) : Exception Case :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => r = .excludingCircumstance ∧ Shielded s }

/-- ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije drugačije propisano.' Condition
encoded: evidence of an offence. It yields to laws. -/
def mustProsecute (r : Reading) : Norm Case Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => evidence.Holds s
    exceptions := [statutoryBar, shieldAsCircumstance r]
    yields := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .prosecute }

/-- Čl. 8 of the law on immunity, read as deleting čl. VI.9 itself. -/
def deletion (r : Reading) : Exception Case :=
  { source := immunitySource "čl. 8", holds := fun _ => r = .deleted }

/-- Čl. VI.9 st. 2 (quoted above). Conditions encoded: a municipal councillor, an act within the duties in the council. Compliant: no prosecution. -/
def notLiable (r : Reading) : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
        act := "Ustav Unsko-sanskog kantona",
        gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
        article := "čl. VI.9 st. 2" }
    scope := Shielded
    exceptions := [deletion r]
    deontic := .duty fun _ c => c = .refrain }

/-- A councillor who reports for a commission of the council knowingly enters false figures in its report on the sale of municipal land. The prosecutor has the
evidence; neither limitation nor amnesty applies. -/
def witness : Case := { councillor := true, withinDuties := true, otherBar := false }

theorem federal_applies (h : Determined [evidence] witness) : (mustProsecute .federalLawKeepsItsRule).applies witness := by
  refine ⟨h _ (List.mem_singleton.2 rfl), ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro hc; exact absurd (show witness.otherBar = true from hc) (by decide)
  · intro hc; exact absurd hc.1 (by decide)

theorem cantonal_applies : (notLiable .federalLawKeepsItsRule).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [notLiable, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact absurd (show Reading.federalLawKeepsItsRule = .deleted from hc) (by decide)

/-- The councillor of `witness` acted within the duties in the council: čl. VI.9 st. 2 excludes the criminal liability and with it the prosecution. There is
evidence of an offence and no law of the Federation excepts councillors: ZKP čl. 18 orders the prosecution. No conduct honours both. Rests on the reading
`federalLawKeepsItsRule`. -/
theorem conflict (h : Determined [evidence] witness) :
    GenuineConflict (mustProsecute .federalLawKeepsItsRule) (notLiable .federalLawKeepsItsRule) := by
  refine ⟨witness, ⟨federal_applies h, cantonal_applies, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => absurd (show Rank.constitution = Rank.law from h) (by decide)) (fun h => h)⟩
  intro c hc
  have h1 : c = Conduct.prosecute := hc.1
  have h2 : c = Conduct.refrain := hc.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-! ## Controls -/

/-- If čl. VI.9 excludes the prosecution in the eyes of the federal law too, that law stops wherever čl. VI.9 does. -/
theorem no_conflict_if_excluding_circumstance :
    ¬ GenuineConflict (mustProsecute .excludingCircumstance) (notLiable .excludingCircumstance) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 (shieldAsCircumstance .excludingCircumstance) (by simp [mustProsecute]) ⟨rfl, hb.1⟩

/-- If čl. 8 of the law on immunity deleted čl. VI.9 itself, nothing is left to collide. -/
theorem no_conflict_if_deleted : ¬ GenuineConflict (mustProsecute .deleted) (notLiable .deleted) := by
  rintro ⟨s, ⟨_, hb, _⟩, _⟩
  exact hb.2 (deletion .deleted) (by simp [notLiable]) rfl

/-- If 'zakonom' in ZKP čl. 18 took in a canton's constitution, the duty would yield to čl. VI.9 and the pair would be settled. -/
theorem settled_if_constitution_is_law :
    Settled (notLiable .federalLawKeepsItsRule)
      { mustProsecute .federalLawKeepsItsRule with yields := fun src => src.rank = .law ∨ src.rank = .constitution } := by
  refine ⟨⟨.express, rfl, Or.inl (Or.inr rfl)⟩, ?_⟩
  have order : Jurisdiction.fbih ≠ .canton "Unsko-sanski" := by decide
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

/-- Outside the duties in the council nothing collides. -/
theorem no_collision_private (r : Reading) (s : Case) (h : s.withinDuties = false) : ¬ Collide (mustProsecute r) (notLiable r) s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3467
