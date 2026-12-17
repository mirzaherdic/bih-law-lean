import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0160, cross-check (MH-436)

Second formalization, written without reading `BihLaw.Findings.Bih0160` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-zdravstvenom-osiguranju/`,
`corpus/fbih/pravilnik-o-nacinu-ostvarivanja-prava-iz-obaveznog-zdravstvenog-osiguranja/` and
`corpus/fbih/zakon-o-upravnom-postupku/`.

**The law.** Zakon o zdravstvenom osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08,
48/11, 36/18, 61/22; no official consolidated text, the corpus applies the five amending acts):

* čl. 62 st. 1: "Radi zaštite prava iz ovog zakona, osiguranim licima se u kantonalnom zavodu
  osiguranja osigurava dvostepenost rješavanja u postupku koji je pokrenulo osigurano lice."
* čl. 62 st. 2: "Drugostepeno rješenje kantonalnog zavoda osiguranja je konačno i protiv njega se
  može pokrenuti upravni spor pred nadležnim sudom."
* čl. 63: the Zakon o općem upravnom postupku applies "ako ovim zakonom nije drugačije uređeno".
* The federal solidarity fund is part of compulsory insurance under this law: čl. 13 st. 2–3 (formed
  at the Federal Institute from contributions for compulsory insurance), čl. 35 st. 2 (the priority
  federal programmes and the most complex forms of care in the basic package), čl. 82 st. 6 (the
  fund pays for them "koji će se pružati osiguranim licima"). So a right financed by the fund is a
  right "iz ovog zakona".
* No article of the law gives the second instance on such rights to another body; the Federal
  Institute's tasks (čl. 100, 104) do not include deciding appeals.

**The bylaw.** Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Službene
novine Federacije BiH 31/02, 20/19), adopted by the Federal Minister of Health under ZZO čl. 35 st. 4:

* čl. 1: it covers the conditions, manner and procedure of rights from compulsory insurance
  "uključujući i prava koja se ostvaruju na teret sredstava fonda solidarnosti", "izuzev prava za
  koja se … uvjeti, način i postupak ostvarivanja uređuju drugim podzakonskim aktima …".
* čl. 2 st. 1: it applies to all persons insured with the cantonal institutes ("osigurana lica").
* čl. 25–28: referral at the cost of the fund; the "ovlašteni nadležni organ" (an organ of the
  cantonal institute authorised by the director of the Federal Institute, čl. 27) gives or refuses
  consent; čl. 28 st. 3: if it refuses, "na zahtjev osiguranog lica, direktor kantonalnog zavoda
  zdravstvenog osiguranja donosi rješenje u kome se iznose razlozi zbog kojih saglasnost nije data".
* čl. 39: two instances in the cantonal institute in a procedure begun by the insured person (the
  law's čl. 62 st. 1, repeated); čl. 40: the cantonal institute's organs decide.
* čl. 41: "Izuzetno od odredaba čl. 39. i 40. ovog pravilnika, o pravima iz obaveznog zdravstvenog
  osiguranja koja se ostvaruju na teret sredstava federalnog fonda solidarnosti, u drugom stepenu
  rješava Federalno ministarstvo zdravstva, u skladu sa odredbama člana 224. stav 4. Zakona o upravnom
  postupku".

**The collision.** An insured person of a cantonal institute asks for treatment at the cost of the
federal solidarity fund; consent is refused and, at the person's request, the director of the
cantonal institute decides by a rješenje (Pravilnik čl. 28 st. 3); the person appeals. ZZO čl. 62
st. 1–2 has the appeal decided in the second instance inside the cantonal institute, whose decision is
final; Pravilnik čl. 41 has the Federal Ministry of Health decide it. Only one body decides the second
instance: no conduct honours both. A bylaw against its law, neither yielding: genuine (`conflict`);
the law is applied (`law_prevails`).

**Readings.**

* The Pravilnik relies on ZUP čl. 224 st. 4 ("O žalbi protiv prvostepenih rješenja kantonalnih organa
  uprave i kantonalnih ustanova donesenih na osnovu federalnih zakona i drugih federalnih propisa
  rješavaju nadležni federalni organ uprave …"). ZUP is a law of the same rank, but ZZO čl. 63 makes it
  give way where the ZZO "drugačije uređuje", and čl. 62 does. ZUP is not modelled as a third norm: it
  cannot lift the bylaw over the special law; it is named here because the bylaw names it.
* The conduct is the body that decides the appeal: the cantonal institute (ZZO čl. 62) or the Federal
  Ministry (Pravilnik čl. 41). The Federal Institute is a third value neither norm allows.
* Čl. 41 does not repeat "u postupku koji je pokrenulo osigurano lice" or name the first-instance body,
  so its scope does not have those conditions; the witness meets them (a request of the insured person,
  decided by the cantonal director). Its exception "Izuzetno od … čl. 39. i 40." names the provisions it
  departs from, not cases it excludes. The exclusion of čl. 1 (rights whose procedure another bylaw or
  agreement regulates) is an `Exception` of the bylaw norm.
* "Dvostepenost … u kantonalnom zavodu" is read as both instances inside the cantonal institute, which
  st. 2 confirms ("Drugostepeno rješenje kantonalnog zavoda osiguranja je konačno").
-/

namespace BihLaw.Findings.Bih0160CrossCheck

open BihLaw

/-- A decision on a right of an insured person that has been appealed. -/
structure Situation where
  /-- a person insured with a cantonal institute ("osigurano lice"; ZZO čl. 62 st. 1, Pravilnik
  čl. 2 st. 1) -/
  insured : Bool
  /-- the procedure was begun by the insured person ("u postupku koji je pokrenulo osigurano lice";
  Pravilnik čl. 28 st. 3 "na zahtjev osiguranog lica") -/
  begunByInsured : Bool
  /-- the right is one from compulsory health insurance under the ZZO ("prava iz ovog zakona") -/
  compulsoryInsuranceRight : Bool
  /-- the right is realised at the cost of the federal solidarity fund -/
  solidarityFund : Bool
  /-- the first-instance decision was made in the cantonal institute (its director, Pravilnik čl. 28
  st. 3) -/
  firstInstanceCantonal : Bool
  /-- the first-instance decision was appealed: a second instance is to be decided -/
  appealed : Bool
  /-- the right's conditions and procedure are regulated by another bylaw, an agreement of the
  cantonal institutes or another act (Pravilnik čl. 1) -/
  otherActGoverns : Bool
  deriving Repr, DecidableEq

/-- Who decides the appeal in the second instance. -/
inductive Conduct where
  | cantonalInstitute
  | federalMinistryOfHealth
  | federalInstitute
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja",
    gazette := "Službene novine Federacije BiH 31/02, 20/19", article }

/-- Pravilnik čl. 1: "izuzev prava za koja se, u skladu sa odredbama Zakona o zdravstvenom osiguranju,
uvjeti, način i postupak ostvarivanja uređuju drugim podzakonskim aktima federalnih, ili kantonalnih
organa vlasti, sporazumom kantonalnih zavoda zdravstvenog osiguranja, ili drugim aktima nadležnih
organa". -/
def otherActExclusion : Exception Situation :=
  { source := pravSrc "čl. 1",
    holds := fun s => s.otherActGoverns = true }

/-- ZZO čl. 62 st. 1–2. Conditions: "prava iz ovog zakona", "osiguranim licima", "u postupku koji je
pokrenulo osigurano lice", "dvostepenost rješavanja" "u kantonalnom zavodu osiguranja" (a first
instance there, appealed). Duty: the second instance is decided in the cantonal institute
("Drugostepeno rješenje kantonalnog zavoda osiguranja je konačno"). -/
def zzoTwoInstances : Norm Situation Conduct :=
  { source := zzoSrc "čl. 62 st. 1; čl. 62 st. 2",
    scope := fun s => s.insured = true ∧ s.begunByInsured = true ∧
      s.compulsoryInsuranceRight = true ∧ s.firstInstanceCantonal = true ∧ s.appealed = true,
    deontic := .duty fun _ c => c = .cantonalInstitute }

/-- Pravilnik čl. 41 (with čl. 2 st. 1). Conditions: "o pravima iz obaveznog zdravstvenog osiguranja
koja se ostvaruju na teret sredstava federalnog fonda solidarnosti", "u drugom stepenu", for persons
insured with a cantonal institute (čl. 2 st. 1). Exception: čl. 1. Duty: "rješava Federalno
ministarstvo zdravstva". -/
def ministryDecides : Norm Situation Conduct :=
  { source := pravSrc "čl. 41",
    scope := fun s => s.insured = true ∧ s.compulsoryInsuranceRight = true ∧
      s.solidarityFund = true ∧ s.appealed = true,
    exceptions := [otherActExclusion],
    deontic := .duty fun _ c => c = .federalMinistryOfHealth }

/-- The witness: an insured person asks for treatment at the cost of the federal solidarity fund,
consent is refused, the cantonal director decides at the person's request (Pravilnik čl. 28 st. 3),
and the person appeals; no other act regulates the right. -/
def witness : Situation :=
  { insured := true, begunByInsured := true, compulsoryInsuranceRight := true,
    solidarityFund := true, firstInstanceCantonal := true, appealed := true,
    otherActGoverns := false }

theorem notExcluded (s : Situation) (h : s.otherActGoverns = false) :
    ∀ e ∈ [otherActExclusion], ¬ e.holds s := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  show ¬ (s.otherActGoverns = true)
  rw [h]
  decide

theorem collide : Collide zzoTwoInstances ministryDecides witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl, rfl⟩, notExcluded witness rfl⟩,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; cases h2⟩

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled zzoTwoInstances ministryDecides ∧
    ¬ Settled ministryDecides zzoTwoInstances :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails zzoTwoInstances ministryDecides witness :=
  (superior_beats_posterior (a := zzoTwoInstances) (b := ministryDecides) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- An insured person of a cantonal institute is refused consent for treatment at the cost of the
federal solidarity fund, the cantonal director decides at the person's request, and the person
appeals. ZZO čl. 62 st. 1–2 has the second instance decided inside the cantonal institute, finally;
Pravilnik čl. 41 has the Federal Ministry of Health decide it. -/
theorem conflict : GenuineConflict zzoTwoInstances ministryDecides :=
  ⟨witness, collide, unsettled⟩

/-- Control: a right not financed by the federal solidarity fund is outside čl. 41, so there is no
collision. -/
theorem no_collision_outside_fund (s : Situation) (h : s.solidarityFund = false) :
    ¬ Collide zzoTwoInstances ministryDecides s := by
  intro hc
  have := hc.2.1.1.2.2.1
  rw [h] at this
  cases this

/-- Control: a right whose procedure another act regulates is excluded by Pravilnik čl. 1. -/
theorem no_collision_other_act (s : Situation) (h : s.otherActGoverns = true) :
    ¬ Collide zzoTwoInstances ministryDecides s :=
  not_collide_of_defeated_right ⟨otherActExclusion, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0160CrossCheck
