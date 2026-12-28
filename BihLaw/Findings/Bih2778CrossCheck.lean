import BihLaw.Defeasible

/-!
# BIH-2778, cross-check (MH-2735)

Voluntary hand-in of a category A weapon in Unsko-sanski kanton: the police station 'neće postupati u skladu sa odredbama
Krivičnog zakona' (Zakon o oružju i municiji čl. 80 st. 4) against its duty to report the offence to the prosecutor (ZKP
čl. 228 st. 1, čl. 233 st. 3).

Written from the claim and the articles only, before the first module was opened.

Changed after the comparison with the first module (the blind text is in the commit before): 'postoje osnovi sumnje' (ZKP čl. 233 st. 3), first written as a plain `Bool`, is
now an `OpenTerm`, as `docs/method/formalizing.md` asks. Nothing else was changed,
except that the theorem on čl. 228 st. 1, which needs no open term, is now `conflict` and the one on čl. 233 st. 3 `conflict_inform`.
-/

namespace BihLaw.Findings.Bih2778CrossCheck

structure Situation where
  /-- Weapon, essential part or ammunition of category A (cantonal law čl. 6, 80 st. 1). -/
  categoryA : Bool
  /-- The person came into its possession (čl. 80 st. 1). -/
  cameIntoPossession : Bool
  /-- Handed in voluntarily to the police station (čl. 80 st. 1, čl. 2 e 7). -/
  handedInVoluntarily : Bool
  /-- A report of unlawful procurement, possession, trade, … had been received before the hand-in (čl. 80 st. 4). -/
  earlierReport : Bool
  /-- čl. 4 st. 1: weapons for the armed forces, the police and other state bodies are outside the law. -/
  forStateBodies : Bool
  /-- Firearm, ammunition or explosive substance (KZ čl. 371 st. 1). -/
  firearmAmmunitionOrExplosive : Bool
  /-- 'čija nabavka građanima uopće nije dozvoljena'. -/
  acquisitionClosedToCitizens : Bool
  procuredOrTraded : Bool
  kept : Bool
  /-- 'neovlašćeno'. -/
  unauthorised : Bool
  /-- A larger quantity: KZ čl. 371 st. 2, up to ten years, so outside ZKP čl. 233 st. 3. -/
  largerQuantity : Bool
  /-- The station's officers, official persons of a body of authority (ZKP čl. 228 st. 1) and authorised official persons
  (čl. 21 g), learned of the offence. -/
  policeKnow : Bool

/-- What the station does about the offence. -/
structure Conduct where
  /-- It treats the hand-in as a criminal offence: reports it and informs the prosecutor. -/
  informsProsecutor : Bool
  /-- It issues the certificate, keeps the record and has the weapon destroyed (čl. 80 st. 2, 3, 7). -/
  recordsHandIn : Bool

/-- KZ čl. 371 st. 1; st. 3 (voluntary hand-in 'može se blaže kazniti') keeps it an offence. -/
def Offence371 (s : Situation) : Prop :=
  s.unauthorised = true ∧ s.firearmAmmunitionOrExplosive = true ∧
    (s.procuredOrTraded = true ∨ (s.kept = true ∧ s.acquisitionClosedToCitizens = true))

/-- Čl. 80 st. 4: 'Ako protiv lica iz stava (1) ovog člana, prije dobrovoljne predaje …, nije zaprimljena prijava zbog
nedozvoljenog nabavljanja, posjedovanja, držanja ili nošenja, …'; čl. 4 st. 1 for the scope of the law. -/
def CantonalScope (s : Situation) : Prop :=
  s.categoryA = true ∧ s.cameIntoPossession = true ∧ s.handedInVoluntarily = true ∧
    s.earlierReport = false ∧ s.forStateBodies = false

/-- Čl. 80 st. 4: 'nadležna policijska stanica neće postupati u skladu sa odredbama Krivičnog zakona Federacije Bosne i
Hercegovine'. Read as: it does not proceed over the offence, so it does not report it. An inference: the KZ gives a police
station nothing to do but to take the act for an offence and pass it on; st. 5 orders the opposite ('će postupiti u skladu
sa odredbama Krivičnog zakona') when the weapon is not handed in; and otherwise st. 4 would say nothing. -/
def cantonal : Norm Situation Conduct where
  source := ⟨.canton "Unsko-sanski", .law, "Zakon o oružju i municiji Unsko-sanskog kantona",
    "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", "čl. 80 st. 4"⟩
  scope := CantonalScope
  deontic := .duty fun _ c => c.informsProsecutor = false

/-- ZKP čl. 228 st. 1: 'Službene i odgovorne osobe u svim organima vlasti u Federaciji … dužne su da prijave krivična djela o
kojima su obaviještene ili za koja saznaju na koji drugi način … i obavijestit će ovlaštenu službenu osobu ili tužilaštvo bez
odlaganja.' It has no exception. For a police officer, who is the authorised person, the report ends with the prosecutor:
čl. 233 st. 3. -/
def report : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 228 st. 1"⟩
  scope := fun s => Offence371 s ∧ s.policeKnow = true
  deontic := .duty fun _ c => c.informsProsecutor = true

/-- The grounds for suspicion are weighed in each case. -/
def grounds : OpenTerm Situation where
  term := "postoje osnovi sumnje"
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 233 st. 3"⟩
  decidedBy := "the authorised officer, under the prosecutor's supervision"
  why := "how much must be known for grounds for suspicion is weighed in each case"

/-- ZKP čl. 233 st. 3: 'Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do
pet godina, ovlaštena službena osoba je dužna obavijestiti tužitelja o svim raspoloživim informacijama … najkasnije sedam
dana'. KZ čl. 371 st. 1 has up to three years; the larger quantity of st. 2 goes to čl. 233 st. 1. -/
def inform : Norm Situation Conduct where
  source := ⟨.fbih, .law, "Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", "čl. 233 st. 3"⟩
  scope := fun s => Offence371 s ∧ s.largerQuantity = false ∧ grounds.Holds s
  deontic := .duty fun _ c => c.informsProsecutor = true

/-- A private person who kept an automatic rifle without authorisation hands it in; nobody had reported them before. -/
def witness : Situation where
  categoryA := true
  cameIntoPossession := true
  handedInVoluntarily := true
  earlierReport := false
  forStateBodies := false
  firearmAmmunitionOrExplosive := true
  acquisitionClosedToCitizens := true
  procuredOrTraded := false
  kept := true
  unauthorised := true
  largerQuantity := false
  policeKnow := true

/-- In the witness the station must inform the prosecutor (čl. 233 st. 3) and must not. Two legal orders, no clause. -/
theorem conflict_inform (h : Determined [grounds] witness) : GenuineConflict cantonal inform := by
  have hg : grounds.Holds witness := h grounds (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [cantonal, inform]) (by simp [cantonal]) (by simp [inform])⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, CantonalScope, witness])
  · exact Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩, rfl, hg⟩
  · intro c h
    have h1 : c.informsProsecutor = false := h.1
    have h2 : c.informsProsecutor = true := h.2
    rw [h1] at h2
    cases h2

/-- The same against the general duty to report of čl. 228 st. 1. -/
theorem conflict : GenuineConflict cantonal report := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [cantonal, report]) (by simp [cantonal]) (by simp [report])⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, CantonalScope, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [report, Offence371, witness])
  · intro c h
    have h1 : c.informsProsecutor = false := h.1
    have h2 : c.informsProsecutor = true := h.2
    rw [h1] at h2
    cases h2

/-- Control, the reading not taken: st. 4 speaks only of the KZ, and leaves the duties of the ZKP alone. -/
def cantonalKzOnly : Norm Situation Conduct :=
  { cantonal with deontic := .duty fun _ _ => True }

/-- On that reading nothing collides. -/
theorem no_conflict_if_kz_only : ¬ GenuineConflict cantonalKzOnly inform := by
  intro ⟨_, h⟩
  exact h.1.2.2 ⟨true, true⟩ ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2778CrossCheck
