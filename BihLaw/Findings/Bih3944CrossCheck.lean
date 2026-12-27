import BihLaw.Defeasible

/-!
# BIH-3944, cross-check (MH-2639)

Second formalization, written from the claim and the articles in `corpus/` only.

A prisoner of the Court of BiH is to be moved to a prison in Republika Srpska. The state minister of justice decides (state law čl. 185 st. 1, 2); under the RS
law the decision is made only with the consent of the RS minister of justice (čl. 243 st. 4).

* `conflict`: the state law allows the decision without that consent, if the state minister finds one of the two grounds.
* `consent_meets_both`: with the consent both laws are met; the clash is with what the state law permits.
* `no_collision_if_only_who_decides`: if čl. 185 left the consent to other laws, nothing would collide.
* `settled_if_rs_law_gives_way`: if čl. 2 or čl. 243 st. 5 of the RS law took back its st. 4, the state law would prevail.
* `st5_would_empty_st4`: why that reading is not taken.
-/

namespace BihLaw.Findings.Bih3944CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)"
    article := article }

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26"
    article := article }

inductive Court where
  | bih
  /-- 'Osnovni sud i Apelacioni sud Brčko Distrikta' -/
  | brcko
  | entity
  deriving DecidableEq

inductive Entity where
  | rs
  | fbih
  deriving DecidableEq

inductive Authority where
  /-- 'Ministarstvo pravde Bosne i Hercegovine' -/
  | stateMinistry
  /-- 'Pravosudna komisija Brčko Distrikta' -/
  | brckoJudicialCommission
  | entityMinistry
  deriving DecidableEq

structure Situation where
  /-- The court that imposed the prison sentence. -/
  sentencedBy : Court
  /-- The person is serving the sentence in a prison (čl. 2 c). -/
  serving : Bool
  /-- Entity of permanent or temporary residence ('prebivalište, odnosno boravište'). -/
  residence : Entity
  /-- Entity of the prison the person would be moved to. -/
  destination : Entity
  /-- Who decides on the transfer. -/
  decidedBy : Authority

structure Conduct where
  /-- The decision on the transfer is made. -/
  decision : Bool
  /-- The RS minister of justice consented to it. -/
  consent : Bool

/-- Čl. 185 st. 1, first ground. -/
def betterTreatment : OpenTerm Situation :=
  { term := "radi efikasnije realizacije tretmana"
    source := stateLaw "čl. 185 st. 1"
    decidedBy := "the state minister of justice (čl. 185 st. 2)"
    why := "The law gives no measure for a more effective treatment; the minister judges it case by case." }

/-- Čl. 185 st. 1, second ground. -/
def securityNeed : OpenTerm Situation :=
  { term := "kada je to neophodno iz sigurnosnih razloga"
    source := stateLaw "čl. 185 st. 1"
    decidedBy := "the state minister of justice (čl. 185 st. 2)"
    why := "The law does not list the security reasons; the minister judges case by case whether they make the transfer necessary." }

/-- Čl. 185 st. 1: 'Upravnik zavoda može predložiti premještaj zatvorenika u drugi zavod u entitetu u kome zatvorenik ima prebivalište, odnosno boravište radi
efikasnije realizacije tretmana ili kada je to neophodno iz sigurnosnih razloga.' St. 2: 'Ministar pravde može donijeti odluku o premještaju i bez
prijedloga upravnika zavoda.' The minister is that of BiH (čl. 2 k). St. 2 drops the proposal only, so the destination and the grounds of st. 1 are kept as conditions of the decision. The law
covers sentences of the Court of BiH served in an entity's prison (čl. 1 st. 6, čl. 257). It names no consent, and where it wants an entity's consent it
says so (čl. 214 st. 2, 3). -/
def ministerMayTransfer : Norm Situation Conduct :=
  { source := stateLaw "čl. 185 st. 1; čl. 185 st. 2"
    scope := fun s => s.sentencedBy = .bih ∧ s.serving = true ∧ s.decidedBy = .stateMinistry ∧ s.destination = s.residence ∧
      (betterTreatment.Holds s ∨ securityNeed.Holds s)
    deontic := .permission fun _ c => c.decision = true }

/-- RS čl. 243 st. 4: 'Rješenje o premještaju zatvorenika Ministarstva pravde Bosne i Hercegovine i Pravosudne komisija Brčko Distrikta Bosne i Hercegovine donosi se
uz saglasnost ministra, kojom se određuje u koju Ustanovu se zatvorenik može premjestiti na izdržavanje kazne zatvora u Republici Srpskoj.' The minister is
the RS minister of justice (čl. 7 st. 1). -/
def onlyWithConsent : Norm Situation Conduct :=
  { source := rsLaw "čl. 243 st. 4"
    scope := fun s => s.serving = true ∧ (s.decidedBy = .stateMinistry ∨ s.decidedBy = .brckoJudicialCommission) ∧ s.destination = .rs
    deontic := .duty fun _ c => c.decision = true → c.consent = true }

/-- A prisoner of the Court of BiH who lives in Republika Srpska serves the sentence in the Federation and is to be moved to a prison in Republika
Srpska. -/
def witness : Situation :=
  { sentencedBy := .bih, serving := true, residence := .rs, destination := .rs, decidedBy := .stateMinistry }

/-- If the state minister finds that security makes the transfer necessary, the state law lets them decide on their own; the RS law forbids the decision
without the consent of the RS minister. Two legal orders; the clauses of the RS law are weighed in `settled_if_rs_law_gives_way`. -/
theorem conflict (h : securityNeed.Holds witness) : GenuineConflict ministerMayTransfer onlyWithConsent := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [ministerMayTransfer, onlyWithConsent, stateLaw, rsLaw]) (fun h => h) (fun h => h)⟩
  intro h; cases h rfl

/-- The same on the other ground. -/
theorem conflict_treatment (h : betterTreatment.Holds witness) : GenuineConflict ministerMayTransfer onlyWithConsent := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [ministerMayTransfer, onlyWithConsent, stateLaw, rsLaw]) (fun h => h) (fun h => h)⟩
  intro h; cases h rfl

/-- A decision with the consent is allowed by the one law and meets the other. -/
theorem consent_meets_both : ∃ c : Conduct, c.decision = true ∧ (c.decision = true → c.consent = true) :=
  ⟨⟨true, true⟩, rfl, fun _ => rfl⟩

/-- Čl. 185 read as naming only who decides and why, leaving other conditions to other laws. -/
def ministerMayTransferAsOtherLawsProvide : Norm Situation Conduct :=
  { ministerMayTransfer with deontic := .permission fun s c => c.decision = true ∧ (s.destination = .rs → c.consent = true) }

/-- Control: on that reading nothing collides. Against it: čl. 214 names a consent where the law wants one. -/
theorem no_collision_if_only_who_decides (s : Situation) : ¬ Collide ministerMayTransferAsOtherLawsProvide onlyWithConsent s := by
  rintro ⟨_, hb, c, ⟨_, hc⟩, hn⟩
  exact hn fun _ => hc hb.1.2.2

/-- RS čl. 2 ('ako drugim zakonom nije drugačije propisano') and čl. 243 st. 5 ('Na izvršenje kazne zatvora i mjere pritvora koje je izrekao Sud Bosne i Hercegovine
primjenjuje se Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera'), read as also taking back st. 4. -/
def onlyWithConsentUnlessStateLaw : Norm Situation Conduct :=
  { onlyWithConsent with yields := fun src => src.act = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera" }

/-- Control: on that reading the RS rule gives way and the collision is no defect. -/
theorem settled_if_rs_law_gives_way : Settled ministerMayTransfer onlyWithConsentUnlessStateLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, onlyWithConsentUnlessStateLaw, onlyWithConsent, ministerMayTransfer, stateLaw, rsLaw])
  | posterior => exact absurd h.1 (by simp [SameOrder, onlyWithConsentUnlessStateLaw, onlyWithConsent, ministerMayTransfer, stateLaw, rsLaw])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, onlyWithConsentUnlessStateLaw, onlyWithConsent, ministerMayTransfer, stateLaw, rsLaw])
    · exact absurd h.1 (by simp [onlyWithConsentUnlessStateLaw, onlyWithConsent, ministerMayTransfer, stateLaw, rsLaw])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- St. 4 with st. 5 as an exception for every sentence of the Court of BiH. -/
def onlyWithConsentExceptStateSentences : Norm Situation Conduct :=
  { onlyWithConsent with exceptions := [{ source := rsLaw "čl. 243 st. 5", holds := fun s => s.sentencedBy = .bih }] }

/-- Why the reading is not taken: st. 4 names the Ministry of Justice of BiH, and with st. 5 as an exception it would bind it for no prisoner of the Court of
BiH. St. 4 and 5 stand in one article, so the rule on consent is what the RS law keeps for itself beside st. 5 (an inference). -/
theorem st5_would_empty_st4 (s : Situation) (h : s.sentencedBy = .bih) : ¬ onlyWithConsentExceptStateSentences.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih3944CrossCheck
