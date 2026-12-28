import BihLaw.Defeasible

/-!
# BIH-2777, cross-check (MH-2735)

Voluntary report of an illegally held weapon in Zeničko-dobojski kanton: no criminal proceedings (Zakon o nabavljanju, držanju i
nošenju oružja i municije čl. 57 st. 6) against the prosecutor's duty to prosecute (ZKP čl. 18), from which only the Federation's
Parliament may free for offences of the Krivični zakon (čl. 122 st. 2).

Written from the claim and the articles only, before the first module was opened.

Changed after the comparison with the first module (the blind text is in the commit before): 'postoje dokazi' (ZKP čl. 18), first written as a plain `Bool`, is
now an `OpenTerm`, as `docs/method/formalizing.md` asks. Nothing else was changed.
-/

namespace BihLaw.Findings.Bih2777CrossCheck

/-- One person, one weapon, and what the authorities know and have done. -/
structure Situation where
  /-- 'Lice koje nelegalno posjeduje oružje' (čl. 57 st. 1), of any category. -/
  possessesIllegally : Bool
  /-- Reported to the nearest police station 'radi predaje ili onesposobljavanja' (čl. 57 st. 1). -/
  reportedForHandInOrDisabling : Bool
  /-- Before the acts the article lists: investigative acts under the misdemeanour law, the start of an investigation or
  urgent investigative acts under the ZKP, and the use of police powers. -/
  beforeAnyInvestigation : Bool
  /-- čl. 1 st. 2: service weapons of the armed forces, the police and other listed bodies are outside the law. -/
  serviceWeapon : Bool
  /-- The weapon is a firearm, ammunition or an explosive substance (KZ čl. 371 st. 1). -/
  firearmAmmunitionOrExplosive : Bool
  /-- 'čija nabavka građanima uopće nije dozvoljena' (KZ čl. 371 st. 1). -/
  acquisitionClosedToCitizens : Bool
  /-- The person made, altered, sold, procured or exchanged it (KZ čl. 371 st. 1, first limb). -/
  procuredOrTraded : Bool
  /-- The person kept it (KZ čl. 371 st. 1, second limb). -/
  kept : Bool
  /-- 'neovlašćeno'. -/
  unauthorised : Bool
  /-- The act is an offence laid down by the cantonal law itself, not by the KZ. -/
  cantonalOffence : Bool
  /-- A law of the Federation frees the act from prosecution (an amnesty of its Parliament, limitation, …). -/
  freedByFederalLaw : Bool

/-- Whether criminal proceedings are started against the person. -/
abbrev Conduct := Bool

/-- The offence of KZ čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje,
municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija nabavka
građanima uopće nije dozvoljena'. St. 3 ('Ko dobrovoljno preda sredstva … može se blaže kazniti') leaves it an offence:
it lets the court punish less, after a prosecution. -/
def Offence371 (s : Situation) : Prop :=
  s.unauthorised = true ∧ s.firearmAmmunitionOrExplosive = true ∧
    (s.procuredOrTraded = true ∨ (s.kept = true ∧ s.acquisitionClosedToCitizens = true))

/-- Čl. 57 st. 6: 'Ako lice postupi u skladu sa stavom (1) ovog člana, a prije istražnih radnji policije … i početka istrage
krivičnog djela, te hitnih istražnih radnji … odnosno početkom primjene policijskih ovlaštenja'; st. 1: 'Lice koje nelegalno
posjeduje oružje dužno je posjedovanje takvog oružja prijaviti najbližoj policijskoj stanici radi predaje ili
onesposobljavanja'; čl. 1 st. 2 for the scope of the law. All categories: for a weapon that needs a permit the canton has its
own offence (čl. 52). -/
def CantonalScope (s : Situation) : Prop :=
  s.possessesIllegally = true ∧ s.reportedForHandInOrDisabling = true ∧
    s.beforeAnyInvestigation = true ∧ s.serviceWeapon = false

/-- The cantonal norm: 'neće se pokretati prekršajni, niti krivični postupak'. -/
def cantonal : Norm Situation Conduct where
  source := ⟨.canton "Zeničko-dobojski", .law, "Zakon o nabavljanju, držanju i nošenju oružja i municije", "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", "čl. 57 st. 6"⟩
  scope := CantonalScope
  deontic := .duty fun _ started => started = false

/-- The evidence is weighed in each case. -/
def evidence : OpenTerm Situation where
  term := "postoje dokazi da je učinjeno krivično djelo"
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 18"⟩
  decidedBy := "the prosecutor, then the court that confirms or rejects the indictment"
  why := "whether the facts and evidence gathered show an offence is weighed in each case"

/-- ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako
zakonom nije drugačije propisano.' The last words are written as an exception, filled by `freed`. -/
def prosecuteUnless (freed : Exception Situation) : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 18"⟩
  scope := fun s => evidence.Holds s ∧ (Offence371 s ∨ s.cantonalOffence = true)
  exceptions := [freed]
  deontic := .duty fun _ started => started = true

/-- Who may free from prosecution: KZ čl. 122 st. 1 (amnesty gives 'oslobođenje od krivičnog gonjenja'), st. 2 'Amnestiju
za krivična djela propisana ovim i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana
zakonom kantona skupština kantona', st. 3 'Amnestija se daje zakonom'. So the 'zakon' of ZKP čl. 18 is a law of the
Federation, or the cantonal law where the act is only a cantonal offence. An inference from the two laws read together. -/
def competentLaw : Exception Situation where
  source := ⟨.fbih, .law, "Krivični zakon Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", "čl. 122 st. 2"⟩
  holds := fun s => s.freedByFederalLaw = true ∨
    (CantonalScope s ∧ s.cantonalOffence = true ∧ ¬ Offence371 s)

def prosecute : Norm Situation Conduct := prosecuteUnless competentLaw

/-- A private person who keeps an automatic rifle (category A, čl. 6a and 6b st. 2: prohibited) without authorisation reports it
to the nearest police station to hand it in, before anybody investigated. It is evidence of the offence of KZ čl. 371 st. 1. -/
def witness : Situation where
  possessesIllegally := true
  reportedForHandInOrDisabling := true
  beforeAnyInvestigation := true
  serviceWeapon := false
  firearmAmmunitionOrExplosive := true
  acquisitionClosedToCitizens := true
  procuredOrTraded := false
  kept := true
  unauthorised := true
  cantonalOffence := false
  freedByFederalLaw := false

/-- In the witness both norms govern, and proceedings cannot be both started and not started. The norms are of two legal
orders and neither yields to the other, so no reconciling rule decides. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict cantonal prosecute := by
  have hev : evidence.Holds witness := h evidence (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [cantonal, prosecute, prosecuteUnless])
    (by simp [cantonal]) (by simp [prosecute, prosecuteUnless])⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, CantonalScope, witness])
  · constructor
    · exact ⟨hev, Or.inl ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩⟩
    · intro e he
      simp only [prosecute, prosecuteUnless, List.mem_singleton] at he
      subst he
      simp [competentLaw, Offence371, witness]
  · intro c h
    have h1 : c = false := h.1
    have h2 : c = true := h.2
    rw [h1] at h2
    cases h2

/-- Control, the reading not taken: any law, a cantonal one too, whatever the offence, is the 'zakon' of ZKP čl. 18. -/
def anyLaw : Exception Situation where
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 18"⟩
  holds := fun s => s.freedByFederalLaw = true ∨ CantonalScope s

/-- On that reading nothing collides. -/
theorem no_conflict_if_any_law : ¬ GenuineConflict cantonal (prosecuteUnless anyLaw) := by
  intro ⟨_, h⟩
  exact h.1.2.1.2 anyLaw (by simp [prosecuteUnless]) (Or.inr h.1.1.1)

/-- Control: where the act is only a cantonal offence, the canton may free from prosecution and nothing collides. -/
theorem no_collision_for_cantonal_offence (s : Situation) (hc : s.cantonalOffence = true) (h : ¬ Offence371 s) :
    ¬ Collide cantonal prosecute s := by
  intro hk
  exact hk.2.1.2 competentLaw (by simp [prosecute, prosecuteUnless]) (Or.inr ⟨hk.1.1, hc, h⟩)

end BihLaw.Findings.Bih2777CrossCheck
