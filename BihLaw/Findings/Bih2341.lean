import BihLaw.Defeasible

/-!
# BIH-2341: the foreign spouse of a citizen of Republika Srpska, both living in the Federation: no facilitated naturalisation (FBiH Zakon o državljanstvu čl. 9) vs open to the spouse of any citizen of BiH (Zakon o državljanstvu BiH čl. 10)

Formalized in MH-1766. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16). "RL": Zakon o državljanstvu Republike Srpske (59/14).

* SL čl. 10: 'Bračni drug državljanina Bosne i Hercegovine - stranac, može steći državljanstvo BiH pod slijedećim uslovima: a) da je brak trajao
  najmanje pet godina prije podnošenja zahtjeva i da još uvijek traje u momentu podnošenja zahtjeva; b) da se odrekne ili na neki drugi način izgubi
  svoje ranije državljanstvo …; c) da ima odobren stalni boravak na teritoriji Bosne i Hercegovine; d) da ne predstavlja prijetnju po sigurnost Bosne i
  Hercegovine.' SL čl. 2 st. 1: every citizen of an entity is a citizen of BiH. SL čl. 31 st. 2: the authorities of the entities decide.
* CL čl. 9: 'Stranac - bračni partner državljanina Federacije može steći državljanstvo Federacije pod sljedećim uvjetima: a) da je brak trajao najmanje
  pet godina …; b) da se odrekne …; c) da ima odobren stalni boravak na teritoriji Bosne i Hercegovine, s tim da u momentu podnošenja zahtjeva ima stalni
  boravak na teritoriji Federacije; d) da ne predstavlja prijetnju …'.
* CL čl. 8 st. 1: 'Stranac … može steći državljanstvo Federacije naturalizacijom ako ispunjava sljedeće uvjete: … b) da ima odobren stalni boravak na
  teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva …'.

**Why CL forbids the grant.** A foreigner acquires the citizenship of the Federation only on a ground of CL (čl. 4 to 15). A spouse outside čl. 9 is left
with čl. 8 ('ako ispunjava') and its three years. The rulebook 85/16 čl. 25 st. 1 tač. d asks the spouse for the partner's 'uvjerenje o
državljanstvu Bosne i Hercegovine i Federacije'.

**'Može steći'** gives no right to a favourable decision. It opens a possibility, and that is what the permission says: the authority may grant. CL takes the
possibility away for the whole class. Because the state's norm is a permission and no duty to grant, a refusal breaks neither law: `refusal_honours_both`.

**No way through the other entity.** RL čl. 12 st. 1 is for the spouse of a citizen of Republika Srpska, but tač. v asks 'da ima odobren stalni boravak na
teritoriji Republike Srpske', as does čl. 11 st. 1 tač. b, for three years: `refused_in_rs_too`.

**Ways round.** The citizen may change to the citizenship of the Federation (CL čl. 27 st. 1; SL čl. 29: 'ako to lice želi'), and čl. 9 then opens
(`no_collision_if_spouse_changes`). SL čl. 10 does not ask for it, and the change is another person's choice. Or the applicant waits for the three years of čl. 8
(`no_collision_if_ordinary_conditions_met`). Neither removes the clash on the day of the application.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and CL čl. 1 says it regulates 'u skladu sa' SL: both name what CL
must be, and neither says that a rule of CL gives way in a given case, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih2341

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

/-- A foreigner married to a citizen of BiH, who applies for citizenship. -/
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
  /-- The earlier citizenship ends before the new one is acquired, or need not end (SL čl. 10 tač. b, CL čl. 9 tač. b, čl. 8 st. 1 tač. f). -/
  earlierCitizenshipSettled : Bool
  /-- The competent authority has found that the applicant is no threat to security (SL čl. 10 tač. d, CL čl. 9 tač. d). A finding made in the case, not
  a reading of the term. -/
  foundNoThreat : Bool
  /-- The further conditions of ordinary naturalisation are met (CL čl. 8 st. 1 tač. a, c, d, e, g to l, st. 2). -/
  ordinaryConditionsFound : Bool
  deriving Repr

/-- The answer to the application. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- The conditions SL čl. 10 tač. a, b and d, CL čl. 9 tač. a, b and d and RL čl. 12 st. 1 tač. a, b and g have in common. -/
def Applicant.sharedConditions (s : Applicant) : Prop :=
  5 ≤ s.marriageYears ∧ s.marriageLasts = true ∧ s.earlierCitizenshipSettled = true ∧ s.foundNoThreat = true

/-- SL čl. 10 (quoted above). Conditions: married to a citizen of BiH, as every applicant of this type is; tač. a, b, d; tač. c, permanent residence
anywhere in BiH. Allowed: the citizenship is granted. -/
def stateNorm : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
        article := "čl. 10" }
    scope := fun s => s.sharedConditions ∧ s.residence ≠ .noneInBiH
    deontic := .permission fun _ c => c = .granted }

/-- CL čl. 9 (quoted above). -/
def Applicant.meetsFbihSpouseRule (s : Applicant) : Prop :=
  s.partner = .federation ∧ s.sharedConditions ∧ s.residence = .federation

/-- CL čl. 8 (quoted above): the only other ground for a spouse who is neither stateless, a refugee, an emigrant nor a former citizen. -/
def Applicant.meetsFbihOrdinaryRule (s : Applicant) : Prop :=
  3 ≤ s.years ∧ s.residence = .federation ∧ s.earlierCitizenshipSettled = true ∧ s.foundNoThreat = true ∧ s.ordinaryConditionsFound = true

/-- CL čl. 9 with čl. 8 st. 1. It governs every application of a foreign spouse for the citizenship of the Federation. Compliant: granted only on one of the
two grounds. -/
def fbihNorm : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 8 st. 1, čl. 9" }
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.meetsFbihSpouseRule ∨ s.meetsFbihOrdinaryRule }

/-- RL čl. 12 st. 1 tač. v and čl. 11 st. 1 tač. b (quoted above): on either ground, permanent residence in Republika Srpska. Their other conditions are
left out, which only makes the refusal below harder to prove. -/
def rsNorm : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 11 st. 1 tač. b, čl. 12 st. 1 tač. v" }
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.residence = .republikaSrpska }

def witness : Applicant :=
  { partner := .republikaSrpska, marriageYears := 6, marriageLasts := true, residence := .federation, years := 0,
    earlierCitizenshipSettled := true, foundNoThreat := true, ordinaryConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm fbihNorm ∧ ¬ Settled fbihNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every spouse of a citizen of Republika Srpska who meets SL čl. 10 and has less than three years of permanent residence. -/
theorem collide_of (s : Applicant) (hp : s.partner = .republikaSrpska) (hc : s.sharedConditions) (hr : s.residence ≠ .noneInBiH)
    (hy : s.years < 3) : Collide stateNorm fbihNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hr⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  rcases h rfl with ⟨hf, _⟩ | ⟨h3, _⟩
  · exact Entity.noConfusion (hp.symm.trans hf)
  · omega

/-- The witness in words: a Turkish citizen has been married for six years to a citizen of Republika Srpska. Both live in Sarajevo, where the applicant
has just been granted permanent residence; the earlier citizenship will end and there is no threat to security. Under the state law citizenship
may be granted to the applicant as the spouse of a citizen of BiH. Under the FBiH law it may not: the partner is no citizen of the Federation, and
the three years of čl. 8 are missing. -/
theorem conflict : GenuineConflict stateNorm fbihNorm :=
  ⟨witness, collide_of witness rfl ⟨by decide, rfl, rfl, rfl⟩ (fun h => Place.noConfusion h) (by decide), unsettled⟩

/-- Republika Srpska refuses the applicant too, so what the state law opens is open through neither entity. -/
theorem refused_in_rs_too : ∀ c, (∀ f, rsNorm.deontic = .duty f → f witness c) → c = .refused := by
  intro c h
  cases c with
  | refused => rfl
  | granted => exact Place.noConfusion (h _ rfl rfl)

/-! ## Controls -/

/-- A refusal breaks neither law, since the state law only opens a possibility. The clash is that CL forbids what SL allows. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, fbihNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- If the partner changes to the citizenship of the Federation (CL čl. 27 st. 1), the two laws agree for a spouse living there. -/
theorem no_collision_if_spouse_changes (s : Applicant) (hp : s.partner = .federation) (hr : s.residence = .federation) :
    ¬ Collide stateNorm fbihNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl ⟨hp, ha.1.1, hr⟩

/-- After three years, with the further conditions of čl. 8, ordinary naturalisation is open. -/
theorem no_collision_if_ordinary_conditions_met (s : Applicant) (h : s.meetsFbihOrdinaryRule) : ¬ Collide stateNorm fbihNorm s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

end BihLaw.Findings.Bih2341
