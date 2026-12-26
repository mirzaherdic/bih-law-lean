import BihLaw.Defeasible

/-!
# BIH-3121: Foreign spouse of a returned emigrant: right to citizenship only on all the conditions of ordinary naturalisation (Zakon o državljanstvu RS čl. 13 st. 2) vs without the three years of residence after five years of marriage (Zakon o državljanstvu BiH čl. 13 st. 2)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* SL čl. 13 st. 2: 'Bračni drug lica navedenog u stavu (1) ovog člana, ima pravo na sticanje državljanstva BiH na osnovu molbe bez ispunjavanja uslova iz člana 9.
  stav (1) tačka b) ukoliko ispuni uslove člana 10. tač. a) i b).' Čl. 9 st. 1 tač. b: three years of permanent residence. Čl. 10 tač. a: five years of marriage
  that still lasts; tač. b: giving up the earlier citizenship, with its exceptions. St. 1 tač. a: 'emigranti koji su se vratili u Bosnu i Hercegovinu'.
* RL čl. 13 st. 2: 'Bračni supružnik lica navedenih u stavu 1. ovog člana ima pravo na sticanje državljanstva Republike Srpske na osnovu zahtjeva uz
  ispunjavanje uslova iz člana 11. ovog zakona.' Čl. 11 st. 1 tač. b: three years of permanent residence in Republika Srpska. St. 1 tač. a: 'iseljenici koji su
  se vratili u Republiku Srpsku'.
* RL čl. 12 st. 1: the spouse of a citizen of Republika Srpska needs five years of marriage, the end of the earlier citizenship and approved permanent residence, for no
  given time.

**'Uz ispunjavanje'**: as in BIH-3120, the gazette's wording is taken as it stands; it makes a right of the possibility of čl. 11. If it were a slip for 'bez', nothing would
collide (`no_collision_if_uz_means_bez`).

**RL čl. 12** helps once the emigrant has the citizenship of Republika Srpska and the spouse has permanent residence there (`no_collision_if_cl_12_met`). In the witness the
emigrant has only just returned and has not acquired it; SL gives the spouse's right by the marriage to a returned emigrant, not to a citizen.

**The other way round** (a marriage of less than five years) RL is the milder law after three years of residence. Čl. 9 of SL is then open to the spouse as to
everyone, so nothing collides there; it is not needed here.

**No way through the other entity.** CL čl. 12 st. 2 is for the spouse of one who returned to the Federation, čl. 8 st. 1 tač. b and čl. 9 tač. c ask for permanent residence there. The couple
lives in Republika Srpska. Read, not modelled.

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3121

/-- A foreigner married to an emigrant who has returned to Republika Srpska; both live there, and the foreigner applies for citizenship. The emigrant falls under st. 1 tač. a of both
articles: left BiH to settle abroad for good, came back, and never lost citizenship of BiH by renunciation or release (SL čl. 14). The applicant has no
other ground: not stateless or a refugee, not an emigrant or an emigrant's descendant, not a former citizen, not of special interest. -/
structure Applicant where
  /-- Full years the marriage had lasted when the application was filed. -/
  marriageYears : Nat
  /-- The marriage still lasts at that time. -/
  marriageLasts : Bool
  /-- The emigrant already has the citizenship of Republika Srpska (RL čl. 12). -/
  partnerIsRsCitizen : Bool
  /-- The applicant has approved permanent residence in Republika Srpska when applying. -/
  permanentResidence : Bool
  /-- Full years of approved permanent residence in Republika Srpska before the application. -/
  years : Nat
  /-- The earlier citizenship ends before the new one is acquired, or need not end (SL čl. 10 tač. b, čl. 9 st. 1 tač. f; RL čl. 11 st. 1 tač. đ, čl. 12 st. 1 tač. b). -/
  earlierCitizenshipSettled : Bool
  /-- The competent authority has found every other condition of SL čl. 9 st. 1 and RL čl. 11 st. 1 met, no threat to security among them, and no ground of SL čl. 9 st. 2 or RL čl. 11
  st. 2 against the applicant. A finding made in the case, not a reading of those terms. -/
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

/-- SL čl. 13 st. 2 (quoted above). Conditions: spouse of a returned emigrant, as every applicant of this type is; čl. 10 tač. a and b; the conditions of čl. 9 other
than st. 1 tač. b. Allowed, as a right: the citizenship is granted. -/
def stateNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 13 st. 2"
    scope := fun s => 5 ≤ s.marriageYears ∧ s.marriageLasts = true ∧ s.earlierCitizenshipSettled = true ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

/-- RL čl. 12 st. 1 (above). -/
def Applicant.meetsRsSpouseRule (s : Applicant) : Prop :=
  s.partnerIsRsCitizen = true ∧ 5 ≤ s.marriageYears ∧ s.marriageLasts = true ∧ s.permanentResidence = true

/-- RL čl. 13 st. 2 with čl. 11 and 12, `freed` saying whom čl. 13 frees from čl. 11 st. 1 tač. b. It governs every application of such a spouse. Compliant: granted only if the earlier
citizenship is settled and the other conditions are met, and the applicant has the three years, is freed from them, or meets čl. 12. -/
def rsRule (freed : Applicant → Prop) : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. b, čl. 12 st. 1, čl. 13 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted →
      s.earlierCitizenshipSettled = true ∧ s.sharedConditionsFound = true ∧ (3 ≤ s.years ∨ freed s ∨ s.meetsRsSpouseRule) }

/-- As printed, 'uz ispunjavanje uslova iz člana 11.': čl. 13 frees nobody. -/
def rsNorm : Norm Applicant Outcome := rsRule fun _ => False

def witness : Applicant :=
  { marriageYears := 10, marriageLasts := true, partnerIsRsCitizen := false, permanentResidence := true, years := 0,
    earlierCitizenshipSettled := true, sharedConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm rsNorm ∧ ¬ Settled rsNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every spouse who meets SL čl. 13 st. 2, has less than three years of permanent residence and is not helped by RL čl. 12. -/
theorem collide_of (s : Applicant) (hm : 5 ≤ s.marriageYears) (hl : s.marriageLasts = true) (he : s.earlierCitizenshipSettled = true)
    (hc : s.sharedConditionsFound = true) (hy : s.years < 3) (hp : s.partnerIsRsCitizen = false ∨ s.permanentResidence = false) :
    Collide stateNorm rsNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hl, he, hc⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  rcases (h rfl).2.2 with h | h | ⟨h1, _, _, h2⟩
  · omega
  · exact h
  · rcases hp with hp | hp
    · exact Bool.false_ne_true (hp.symm.trans h1)
    · exact Bool.false_ne_true (hp.symm.trans h2)

/-- The witness in words: an Australian citizen has been married for ten years to an emigrant from Banja Luka. The couple has just come back there; the applicant has been granted
permanent residence and will give up the Australian citizenship, the emigrant has not yet acquired citizenship, and everything else is found met. SL gives the applicant a
right to citizenship without three years of residence. RL gives it only with them. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness, collide_of witness (by decide) rfl rfl rfl (by decide) (Or.inl rfl), unsettled⟩

/-! ## Controls -/

/-- The reading not taken: 'uz' is a slip for 'bez'. -/
theorem no_collision_if_uz_means_bez (s : Applicant) : ¬ Collide stateNorm (rsRule fun _ => True) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.1, ha.1.2.2.2, Or.inr (Or.inl trivial)⟩

/-- Once the emigrant is a citizen of Republika Srpska and the spouse has permanent residence there, RL čl. 12 opens the same. -/
theorem no_collision_if_cl_12_met (s : Applicant) (hp : s.partnerIsRsCitizen = true) (hr : s.permanentResidence = true) :
    ¬ Collide stateNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.1, ha.1.2.2.2, Or.inr (Or.inr ⟨hp, ha.1.1, ha.1.2.1, hr⟩)⟩

/-- After three years of residence the two laws agree. -/
theorem no_collision_after_three_years (s : Applicant) (h : 3 ≤ s.years) : ¬ Collide stateNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.1, ha.1.2.2.2, Or.inl h⟩

end BihLaw.Findings.Bih3121
