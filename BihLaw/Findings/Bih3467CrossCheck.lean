import BihLaw.Defeasible

/-!
# BIH-3467, cross-check (MH-2510)

Criminal prosecution of a member of a municipal council in Unsko-sanski kanton for an act in office. Written from the
articles and the claim alone, before the first module was opened. After the comparison the evidence was made
an open term, and `no_collision_if_excluding_circumstance` and `conflict_other_act` were added.
-/

namespace BihLaw.Findings.Bih3467CrossCheck

/-- The office in which the act was done. -/
inductive Office where
  | municipalCouncilInUsk
  | municipalCouncilElsewhere
  /-- Parliament of the Federation or a cantonal assembly (Zakon o imunitetu čl. 3 st. 1) -/
  | federalOrCantonalLegislature
  | none
  deriving DecidableEq

inductive Act where
  /-- 'izraženo mišljenje' or 'dati glas' in the body -/
  | opinionOrVote
  /-- another act within the duties in the body -/
  | otherWithinDuties
  | outsideDuties
  deriving DecidableEq

structure Case where
  office : Office
  act : Act
  /-- Another law excludes the prosecution (time limits, amnesty, immunity of a witness, …). -/
  excludedByOtherLaw : Prop

def kzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- KZP čl. 18: 'ako postoje dokazi da je učinjeno krivično djelo'. -/
def evidence : OpenTerm Case where
  term := "postoje dokazi da je učinjeno krivično djelo"
  source := kzp "čl. 18"
  decidedBy := "the prosecutor, then the court that confirms or rejects the indictment"
  why := "whether the facts and evidence gathered show an offence is weighed in each case"

structure Conduct where
  prosecuted : Bool
  convicted : Bool

def ustavUsk : String := "Ustav Unsko-sanskog kantona"
def ustavGazette : String := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst), 11/04"

/-- Constitution of the canton čl. VI.9 st. 2: "Članovi općinskog vijeća ne podliježu krivično pravnoj ni građansko
pravnoj odgovornosti za radnje koje čine u okviru svojih dužnosti u općinskom vijeću." Conditions: a member of a
municipal council in the canton; an act within the duties there. Honoured by neither prosecuting nor convicting: under
the procedure law circumstances 'koje isključuju krivičnu odgovornost' end the prosecution already in the
investigation (KZP FBiH čl. 239 st. 1 tač. b), not only by an acquittal. -/
def notLiable : Norm Case Conduct where
  source := ⟨.canton "Unsko-sanski", .constitution, ustavUsk, ustavGazette, "čl. VI.9 st. 2"⟩
  scope s := s.office = .municipalCouncilInUsk ∧ s.act ≠ .outsideDuties
  deontic := .duty fun _ c => c.prosecuted = false ∧ c.convicted = false

/-- Zakon o imunitetu FBiH čl. 3 st. 1, with čl. 2 ('Ovim zakonom se utvrđuju osobe koje imaju pravo pozvati se na svoj
imunitet u odbrani u krivičnom … postupku'): members of the two houses of the Parliament and of the cantonal
legislatures, for acts within their duties there. Members of a municipal council are not named. -/
def immunityLaw : Exception Case where
  source := ⟨.fbih, .law, "Zakon o imunitetu Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 19/03",
    "čl. 2; čl. 3 st. 1"⟩
  holds s := s.office = .federalOrCantonalLegislature ∧ s.act ≠ .outsideDuties

/-- 'osim ako zakonom nije drugačije propisano' (KZP čl. 18): any other law that excludes the prosecution. -/
def otherLaw : Exception Case where
  source := kzp "čl. 18"
  holds s := s.excludedByOtherLaw

/-- KZP FBiH čl. 18: "Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim
ako zakonom nije drugačije propisano." Condition: evidence of a crime; the exception kept apart. 'Zakon' is read as a
law, not the constitution of a canton (control `defeated_if_constitution_counts`). -/
def mustProsecute : Norm Case Conduct where
  source := otherLaw.source
  scope s := evidence.Holds s
  exceptions := [immunityLaw, otherLaw]
  deontic := .duty fun _ c => c.prosecuted = true

/-- There is evidence that a member of a municipal council in the canton committed a crime (abuse of office) by the vote
they gave in the council; no other law excludes the prosecution. -/
def witness : Case := ⟨.municipalCouncilInUsk, .opinionOrVote, False⟩

/-- … by another act within the duties there (a false report of a commission of the council). -/
def witnessOther : Case := ⟨.municipalCouncilInUsk, .otherWithinDuties, False⟩

theorem mustProsecute_applies {s : Case} (h : Determined [evidence] s) (ho : s.office = .municipalCouncilInUsk)
    (hx : ¬ s.excludedByOtherLaw) : mustProsecute.applies s := by
  refine ⟨h _ (List.mem_singleton.2 rfl), ?_⟩
  intro e he h
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact absurd (ho.symm.trans h.1) (by decide)
  · exact hx h

/-- **BIH-3467, second formalization.** In `witness` the prosecutor has to prosecute, for there is evidence and no law,
the law on immunity included, exempts a member of a municipal council; the constitution of the canton exempts that
member from criminal liability. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict notLiable mustProsecute :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [witness]⟩, mustProsecute_applies h rfl id,
      fun c h => by
        have h1 : c.prosecuted = false := h.1.1
        have h2 : c.prosecuted = true := h.2
        rw [h1] at h2
        cases h2⟩,
    unsettled_of_order_ne (by simp [notLiable, mustProsecute, otherLaw, kzp]) id id⟩

/-- The same for an act within the duties that is neither an opinion nor a vote. -/
theorem conflict_other_act (h : Determined [evidence] witnessOther) : GenuineConflict notLiable mustProsecute :=
  ⟨witnessOther,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [witnessOther]⟩, mustProsecute_applies h rfl id,
      fun c h => by
        have h1 : c.prosecuted = false := h.1.1
        have h2 : c.prosecuted = true := h.2
        rw [h1] at h2
        cases h2⟩,
    unsettled_of_order_ne (by simp [notLiable, mustProsecute, otherLaw, kzp]) id id⟩

/-- Čl. VI.9 st. 1: "Krivični postupak ili građanska parnica ne mogu biti pokrenuti protiv člana općinskog vijeća … zbog
izraženog mišljenja i datog glasa u općinskom vijeću." -/
def noProceedings : Norm Case Conduct where
  source := ⟨.canton "Unsko-sanski", .constitution, ustavUsk, ustavGazette, "čl. VI.9 st. 1"⟩
  scope s := s.office = .municipalCouncilInUsk ∧ s.act = .opinionOrVote
  deontic := .duty fun _ c => c.prosecuted = false

/-- The same case under st. 1, which bars the proceedings in so many words: for a vote the conflict does not depend on
how 'ne podliježu odgovornosti' in st. 2 is read. -/
theorem conflict_vote (h : Determined [evidence] witness) : GenuineConflict noProceedings mustProsecute :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, mustProsecute_applies h rfl id,
      fun c h => by
        have h1 : c.prosecuted = false := h.1
        have h2 : c.prosecuted = true := h.2
        rw [h1] at h2
        cases h2⟩,
    unsettled_of_order_ne (by simp [noProceedings, mustProsecute, otherLaw, kzp]) id id⟩

/-- St. 2 read as a defence only: the member may be prosecuted and must be acquitted (as Zakon o imunitetu čl. 4 st. 1
says of the immunity it gives, 'ne može se smatrati općom preprekom za krivično gonjenje'). -/
def defenceOnly : Norm Case Conduct :=
  { notLiable with deontic := .duty fun _ c => c.convicted = false }

/-- Control: on that reading prosecution followed by an acquittal honours both. -/
theorem no_collision_if_defence_only (s : Case) : ¬ Collide defenceOnly mustProsecute s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

/-- Čl. 18 with 'zakonom' read to take in the constitution of the canton. -/
def mustProsecuteUnlessConstitution : Norm Case Conduct :=
  { mustProsecute with exceptions := [immunityLaw, otherLaw, ⟨notLiable.source, notLiable.scope⟩] }

/-- Control: on that reading čl. 18 never meets čl. VI.9 st. 2. -/
theorem defeated_if_constitution_counts (s : Case) : ¬ Collide notLiable mustProsecuteUnlessConstitution s :=
  fun h => h.2.1.2 ⟨notLiable.source, notLiable.scope⟩ (by simp [mustProsecuteUnlessConstitution]) h.1.1

/-- KZP čl. 231 st. 3 and 239 st. 1 tač. b and d with čl. VI.9 as one of the 'okolnosti koje isključuju' the prosecution or
the liability. -/
def mustProsecuteUnlessExcluded : Norm Case Conduct :=
  { mustProsecute with exceptions := [immunityLaw, otherLaw, ⟨kzp "čl. 231 st. 3; čl. 239 st. 1", notLiable.scope⟩] }

/-- Control: on that reading the federal law itself stops wherever čl. VI.9 st. 2 does. -/
theorem no_collision_if_excluding_circumstance (s : Case) : ¬ Collide notLiable mustProsecuteUnlessExcluded s :=
  fun h => h.2.1.2 ⟨kzp "čl. 231 st. 3; čl. 239 st. 1", notLiable.scope⟩ (by simp [mustProsecuteUnlessExcluded]) h.1.1

end BihLaw.Findings.Bih3467CrossCheck
