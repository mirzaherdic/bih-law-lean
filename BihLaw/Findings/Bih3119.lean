import BihLaw.Defeasible

/-!
# BIH-3119: Foreign spouse of a citizen of the Federation, both living in Republika Srpska: no facilitated naturalisation (Zakon o državljanstvu RS čl. 12 st. 1) vs open to the spouse of any citizen of BiH (Zakon o državljanstvu BiH čl. 10)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* SL čl. 10: 'Bračni drug državljanina Bosne i Hercegovine - stranac, može steći državljanstvo BiH pod slijedećim uslovima: a) da je brak trajao najmanje pet
  godina prije podnošenja zahtjeva i da još uvijek traje u momentu podnošenja zahtjeva; b) da se odrekne ili na neki drugi način izgubi svoje ranije
  državljanstvo …; c) da ima odobren stalni boravak na teritoriji Bosne i Hercegovine; d) da ne predstavlja prijetnju po sigurnost Bosne i Hercegovine.'
* RL čl. 12 st. 1: 'Bračni supružnik državljanina Republike Srpske koji je strani državljanin može steći državljanstvo Republike Srpske pod sljedećim
  uslovima: a) …; b) …; v) da ima odobren stalni boravak na teritoriji Republike Srpske i g) da ne predstavlja prijetnje …'.
* RL čl. 11 st. 1 tač. b: three years of permanent residence in Republika Srpska.
* CL čl. 9 tač. c: 's tim da u momentu podnošenja zahtjeva ima stalni boravak na teritoriji Federacije'; čl. 8 st. 1 tač. b the same.

**Why RL forbids the grant.** A foreigner acquires the citizenship of Republika Srpska only on a ground of RL (čl. 5). A spouse outside čl. 12 is left with
čl. 11 ('ako ispunjava') and its three years. RL čl. 2 st. 1 and SL čl. 2 st. 1 keep the two citizenships apart: the citizen of the Federation is a citizen of BiH and
not of Republika Srpska.

**'Može steći'** gives no right to a favourable decision. SL opens a possibility and RL closes it for the whole class. A refusal in the single case breaks neither law
(`refusal_honours_both`).

**No way through the other entity**, since the couple lives in Republika Srpska: `refused_in_federation_too`.

**Ways round.** The citizen may change to the citizenship of Republika Srpska (RL čl. 29 st. 1), and čl. 12 then opens (`no_collision_if_partner_changes`). SL
čl. 10 does not ask for it, and the change is another person's choice. Or the applicant waits for the three years of čl. 11
(`no_collision_if_ordinary_conditions_met`). Neither removes the clash on the day of the application.

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3119

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

/-- Where the applicant has approved permanent residence. -/
inductive Place where
  | federation
  | republikaSrpska
  | brcko
  | noneInBiH
  deriving DecidableEq, Repr

/-- A foreigner married to a citizen of BiH, who applies for citizenship. Neither stateless nor a refugee, nor an emigrant or an emigrant's descendant or spouse, nor a
former citizen, nor of special interest (RL čl. 13, 16, 17, 28). -/
structure Applicant where
  /-- The entity citizenship of the husband or wife. -/
  partner : Entity
  /-- Full years the marriage had lasted when the application was filed. -/
  marriageYears : Nat
  /-- The marriage still lasts at that time. -/
  marriageLasts : Bool
  /-- Permanent residence when applying. -/
  residence : Place
  /-- Full years of approved permanent residence before the application, all of them in that place. -/
  years : Nat
  /-- The earlier citizenship ends before the new one is acquired, or need not end (SL čl. 10 tač. b, RL čl. 12 st. 1 tač. b, čl. 11 st. 1 tač. đ). -/
  earlierCitizenshipSettled : Bool
  /-- The competent authority has found that the applicant is no threat to security (SL čl. 10 tač. d, RL čl. 12 st. 1 tač. g). A finding made in the case,
  not a reading of the term. -/
  foundNoThreat : Bool
  /-- The further conditions of ordinary naturalisation are found met (RL čl. 11 st. 1 tač. a, v, g, d, e, z to k, st. 2). -/
  ordinaryConditionsFound : Bool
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

/-- The conditions SL čl. 10 tač. a, b and d and RL čl. 12 st. 1 tač. a, b and g have in common. -/
def Applicant.sharedConditions (s : Applicant) : Prop :=
  5 ≤ s.marriageYears ∧ s.marriageLasts = true ∧ s.earlierCitizenshipSettled = true ∧ s.foundNoThreat = true

/-- SL čl. 10 (quoted above). Conditions: married to a citizen of BiH, as every applicant of this type is; tač. a, b, d; tač. c, permanent residence anywhere in BiH.
Allowed: the citizenship is granted. -/
def stateNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 10"
    scope := fun s => s.sharedConditions ∧ s.residence ≠ .noneInBiH
    deontic := .permission fun _ c => c = .granted }

/-- RL čl. 12 st. 1 (quoted above). -/
def Applicant.meetsRsSpouseRule (s : Applicant) : Prop :=
  s.partner = .republikaSrpska ∧ s.sharedConditions ∧ s.residence = .republikaSrpska

/-- RL čl. 11 (quoted above): the only other ground for an applicant of this type. -/
def Applicant.meetsRsOrdinaryRule (s : Applicant) : Prop :=
  3 ≤ s.years ∧ s.residence = .republikaSrpska ∧ s.earlierCitizenshipSettled = true ∧ s.foundNoThreat = true ∧ s.ordinaryConditionsFound = true

/-- RL čl. 12 st. 1 with čl. 11 st. 1. It governs every application of a foreign spouse for the citizenship of Republika Srpska. Compliant: granted only on one of
the two grounds. -/
def rsNorm : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1, čl. 12 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.meetsRsSpouseRule ∨ s.meetsRsOrdinaryRule }

/-- CL čl. 8 st. 1 tač. b and čl. 9 tač. c: on either ground, permanent residence in the Federation on the day of filing. Their other conditions are left out, which
only makes the refusal below harder to prove. -/
def fbihNorm : Norm Applicant Outcome :=
  { source := fbihSource "čl. 8 st. 1 tač. b, čl. 9 tač. c"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.residence = .federation }

def witness : Applicant :=
  { partner := .federation, marriageYears := 6, marriageLasts := true, residence := .republikaSrpska, years := 0,
    earlierCitizenshipSettled := true, foundNoThreat := true, ordinaryConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm rsNorm ∧ ¬ Settled rsNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every spouse of a citizen of the Federation who meets SL čl. 10 and has less than three years of permanent residence. -/
theorem collide_of (s : Applicant) (hp : s.partner = .federation) (hc : s.sharedConditions) (hr : s.residence ≠ .noneInBiH)
    (hy : s.years < 3) : Collide stateNorm rsNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hr⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  rcases h rfl with ⟨hf, _⟩ | ⟨h3, _⟩
  · exact Entity.noConfusion (hp.symm.trans hf)
  · omega

/-- The witness in words: a Turkish citizen has been married for six years to a citizen of the Federation. Both live in Prijedor, where the applicant has just been
granted permanent residence; the earlier citizenship will end and there is no threat to security. Under SL citizenship may be granted to the spouse of a citizen of
BiH. Under RL it may not: the partner is no citizen of Republika Srpska, and the three years of čl. 11 are missing. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness, collide_of witness rfl ⟨by decide, rfl, rfl, rfl⟩ (fun h => Place.noConfusion h) (by decide), unsettled⟩

/-- The Federation refuses the applicant too, so what SL opens is open through neither entity. -/
theorem refused_in_federation_too : ∀ c, (∀ f, fbihNorm.deontic = .duty f → f witness c) → c = .refused := by
  intro c h
  cases c with
  | refused => rfl
  | granted => exact Place.noConfusion (h _ rfl rfl)

/-! ## Controls -/

/-- A refusal breaks neither law. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, rsNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- If the partner changes to the citizenship of Republika Srpska (RL čl. 29 st. 1), the two laws agree for a spouse living there. -/
theorem no_collision_if_partner_changes (s : Applicant) (hp : s.partner = .republikaSrpska) (hr : s.residence = .republikaSrpska) :
    ¬ Collide stateNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl ⟨hp, ha.1.1, hr⟩

/-- After three years, with the further conditions of čl. 11, ordinary naturalisation is open. -/
theorem no_collision_if_ordinary_conditions_met (s : Applicant) (h : s.meetsRsOrdinaryRule) : ¬ Collide stateNorm rsNorm s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

end BihLaw.Findings.Bih3119
