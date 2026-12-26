import BihLaw.Defeasible

/-!
# BIH-3116: Years of residence spent partly in the Federation or Brčko: naturalisation closed (Zakon o državljanstvu RS čl. 11 st. 1 tač. b, čl. 16 st. 1) vs open on residence anywhere in BiH (Zakon o državljanstvu BiH čl. 9 st. 1 tač. b, čl. 12 st. 1)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* RL čl. 11 st. 1 tač. b: 'da ima odobren stalni boravak na teritoriji Republike Srpske najmanje tri godine prije podnošenja zahtjeva'. RL čl. 16 st. 1:
  'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo Republike Srpske, bez ispunjavanja uslova iz člana 11. stav 1. t. b), …,
  samo ako u statusu lica bez državljanstva ili izbjeglice ima neprekidan boravak na teritoriji Republike Srpske u trajanju od pet godina prije podnošenja zahtjeva.'
* SL čl. 9 st. 1 tač. b: 'da ima odobren stalni boravak na teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva'. SL čl. 12 st. 1: the
  same as RL čl. 16 st. 1, with 'neprekidan boravak na teritoriji Bosne i Hercegovine u trajanju od pet godina'.
* CL čl. 8 st. 1 tač. b and čl. 11 st. 1 count the years anywhere in BiH, 's tim da u momentu podnošenja zahtjeva ima' permanent residence (stay) in the
  Federation.

**Two conflicts, one shape**: `conflict` for ordinary naturalisation (three years of permanent residence), `conflict_refugee` for refugees and stateless persons
(five years of uninterrupted stay). The same words stand in the rules for the refugee's child (RL čl. 16 st. 2, SL čl. 12 st. 2) and for one who once gave the
citizenship up (RL čl. 28 st. 1, SL čl. 14); these are not formalized.

**Why RL forbids the grant.** 'Ako ispunjava' and 'samo ako': a foreigner without another ground gets the citizenship only on čl. 11 or čl. 16.

**'Može steći'** gives no right to a favourable decision. SL opens a possibility, and RL closes it for the whole class. A refusal in the single case breaks neither
law (`refusal_honours_both`).

**No way through the other entity.** The applicant lives in Republika Srpska, and CL asks for residence in the Federation on the day of filing:
`refused_in_federation_too`.

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3116

/-- Where in BiH the applicant lives when applying. -/
inductive Place where
  | federation
  | republikaSrpska
  | brcko
  deriving DecidableEq, Repr

/-- A foreigner or stateless person with approved residence in BiH who applies for citizenship. No other ground is at hand: the applicant is not the spouse of a
citizen of BiH, nor an emigrant or an emigrant's descendant or spouse, nor a former citizen, and is of no special benefit (RL čl. 12, 13, 17, 28; SL čl. 10, 13 to 15). -/
structure Applicant where
  livesIn : Place
  /-- Full years of approved permanent residence in Republika Srpska before the application. -/
  permanentInRs : Nat
  /-- Full years of approved permanent residence in the Federation or the Brčko Distrikt, joined to those in Republika Srpska without a gap. -/
  permanentElsewhere : Nat
  /-- The applicant is stateless or has refugee status. -/
  statelessOrRefugee : Bool
  /-- Full years of stay in Republika Srpska in that status, before the application. -/
  stayInRs : Nat
  /-- Full years of stay in the Federation or the Brčko Distrikt in that status, joined to those in Republika Srpska without a gap. -/
  stayElsewhere : Nat
  /-- The competent authority has found every other condition that both laws set for the ground relied on met, and no ground of RL čl. 11 st. 2 or SL čl. 9 st. 2 against
  the applicant. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- The answer to the application. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- SL čl. 9 st. 1 (quoted above). Conditions: three years of permanent residence anywhere in BiH; the others as found. Allowed: granted. -/
def stateNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 9 st. 1 tač. b"
    scope := fun s => 3 ≤ s.permanentInRs + s.permanentElsewhere ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

/-- SL čl. 12 st. 1 (quoted above). Conditions: stateless or a refugee; five years of uninterrupted stay in that status anywhere in BiH; the others as found. -/
def stateRefugeeNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 12 st. 1"
    scope := fun s => s.statelessOrRefugee = true ∧ 5 ≤ s.stayInRs + s.stayElsewhere ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

/-- RL čl. 11 st. 1 tač. b and čl. 16 st. 1 (quoted above). It governs every application of such a person for the citizenship of Republika Srpska. Compliant:
granted only on one of the two grounds, each with its years in Republika Srpska. -/
def rsNorm : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. b, čl. 16 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted →
      s.sharedConditionsFound = true ∧ (3 ≤ s.permanentInRs ∨ (s.statelessOrRefugee = true ∧ 5 ≤ s.stayInRs)) }

/-- CL čl. 8 st. 1 tač. b and čl. 11 st. 1: on either ground, residence in the Federation on the day of filing. Their other conditions are left out, which
only makes the refusal below harder to prove. -/
def fbihNorm : Norm Applicant Outcome :=
  { source := fbihSource "čl. 8 st. 1 tač. b, čl. 11 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.livesIn = .federation }

/-- Two years of permanent residence in Sarajevo, then two in Banja Luka. -/
def witness : Applicant :=
  { livesIn := .republikaSrpska, permanentInRs := 2, permanentElsewhere := 2, statelessOrRefugee := false, stayInRs := 0, stayElsewhere := 0,
    sharedConditionsFound := true }

/-- A refugee: three years in Mostar, then two in Bijeljina, without permanent residence. -/
def refugee : Applicant :=
  { livesIn := .republikaSrpska, permanentInRs := 0, permanentElsewhere := 0, statelessOrRefugee := true, stayInRs := 2, stayElsewhere := 3,
    sharedConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm rsNorm ∧ ¬ Settled rsNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

theorem unsettled_refugee : ¬ Settled stateRefugeeNorm rsNorm ∧ ¬ Settled rsNorm stateRefugeeNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- RL forbids the grant to whoever lacks the years in Republika Srpska on both grounds. -/
theorem rs_forbids (s : Applicant) (h3 : s.permanentInRs < 3) (h5 : s.stayInRs < 5) :
    ¬ (Outcome.granted = .granted →
      s.sharedConditionsFound = true ∧ (3 ≤ s.permanentInRs ∨ (s.statelessOrRefugee = true ∧ 5 ≤ s.stayInRs))) := by
  intro h
  rcases (h rfl).2 with h | ⟨_, h⟩ <;> omega

/-- The witness in words: a Turkish engineer had permanent residence in Sarajevo for two years, moved, and has now had it in Banja Luka for two; everything else
is found met. Under SL the four years in BiH are enough and citizenship may be granted. RL counts only the two years in Republika Srpska, so the ministry
may not grant it. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl,
    rs_forbids witness (by decide) (by decide)⟩, unsettled⟩

/-- The refugee's five years of stay, three of them in Mostar, are enough for SL čl. 12 and not for RL čl. 16. -/
theorem conflict_refugee : GenuineConflict stateRefugeeNorm rsNorm :=
  ⟨refugee, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl,
    rs_forbids refugee (by decide) (by decide)⟩, unsettled_refugee⟩

/-- The Federation refuses both too, since they live in Republika Srpska. -/
theorem refused_in_federation_too (s : Applicant) (hs : s.livesIn = .republikaSrpska) :
    ∀ c, (∀ f, fbihNorm.deontic = .duty f → f s c) → c = .refused := by
  intro c h
  cases c with
  | refused => rfl
  | granted => exact Place.noConfusion (hs.symm.trans (h _ rfl rfl))

/-! ## Controls -/

/-- A refusal breaks neither law. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, rsNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- Whoever has spent all the years in Republika Srpska meets both laws. -/
theorem no_collision_if_all_years_in_rs (s : Applicant) (hp : s.permanentElsewhere = 0) : ¬ Collide stateNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inl (by have := ha.1.1; omega)⟩

theorem no_collision_if_whole_stay_in_rs (s : Applicant) (hp : s.stayElsewhere = 0) : ¬ Collide stateRefugeeNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2, Or.inr ⟨ha.1.1, by have := ha.1.2.1; omega⟩⟩

end BihLaw.Findings.Bih3116
