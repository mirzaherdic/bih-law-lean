import BihLaw.Defeasible

/-!
# BIH-1674, cross-check (MH-1504)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

Zakon o apotekarskoj djelatnosti čl. 50 st. 2: in a depot only the record of consumption is kept. Rulebook 44/12
čl. 38 st. 1: an 'apoteka', which by čl. 2 st. 2 means every organisational form, depots included, must keep a record
of medicines dispensed on a repeat prescription.
-/

namespace BihLaw.Findings.Bih1674CrossCheck

/-- The organisational forms: law čl. 3 st. 2, rulebook čl. 2 st. 1. -/
inductive Form where
  /-- 'apotekama zdravstvenim ustanovama, u svim oblicima svojine' -/
  | institution
  /-- 'njihovim ograncima' -/
  | branch
  /-- '[njihovim] depoima' -/
  | depot
  /-- 'apotekama u privatnoj praksi' -/
  | privatePractice
  /-- 'bolničkim apotekama' -/
  | hospital
  deriving DecidableEq

/-- A place where pharmacy activity is carried out in the Federation, with the work it does ('u skladu sa obimom svog
rada', rulebook čl. 38 st. 1). -/
structure Pharmacy where
  form : Form
  /-- it dispenses medicines on repeat prescriptions ('na ponovljiv recept') -/
  repeatPrescriptions : Bool
  /-- it handles narcotics, which a depot may not dispense (law čl. 47 st. 2) -/
  narcotics : Bool
  /-- it trades in poisons -/
  poisons : Bool
  /-- it makes magistral or galenic medicines, which a depot does not (law čl. 15 st. 2) -/
  laboratory : Bool
  /-- approved under earlier rules and still within the six months of rulebook čl. 51 st. 1 (over since 2012) -/
  inTransition : Bool

/-- The records the pharmacy keeps. -/
structure Records where
  /-- 'evidencija o potrošnji lijekova' (law čl. 50) -/
  consumption : Bool
  /-- 'evidenciju izdavanih lijekova na ponovljiv recept' (rulebook čl. 38 st. 1) -/
  repeatPrescriptions : Bool
  /-- 'prometa opojnih droga' -/
  narcotics : Bool
  /-- 'prometa otrova' -/
  poisons : Bool
  /-- 'laboratorijski dnevnik' -/
  laboratory : Bool
  /-- 'knjige evidencije prometa' -/
  traffic : Bool

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o apotekarskoj djelatnosti"
    gazette := "Službene novine Federacije BiH 40/10", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije"
    gazette := "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19", article }

/-- What čl. 50 st. 2 lets a depot do: keep the record of consumption and nothing else. -/
def OnlyConsumption (r : Records) : Prop :=
  r.consumption = true ∧ r.repeatPrescriptions = false ∧ r.narcotics = false ∧ r.poisons = false ∧
    r.laboratory = false ∧ r.traffic = false

/-- Law čl. 50 st. 2: "Izuzetno od stava 1. ovog člana, u depou apoteke se vodi samo evidencija o potrošnji
lijekova." The depot is released from every other record; a permission to keep only this one. -/
def depotRecords : Norm Pharmacy Records :=
  { source := law "čl. 50 st. 2"
    enacted := 20100722
    scope := fun p => p.form = .depot
    deontic := .permission fun _ r => OnlyConsumption r }

/-- 'Izraz apoteka u smislu ovog pravilnika se upotrebljava za sve vrste organizacionih oblika iz stava 1. ovog člana,
ukoliko ovim pravilnikom nije drugačije određeno' (čl. 2 st. 2). The rulebook says nothing else for čl. 38. -/
def IsApoteka (p : Pharmacy) : Prop :=
  p.form = .institution ∨ p.form = .branch ∨ p.form = .depot ∨ p.form = .privatePractice ∨ p.form = .hospital

/-- Rulebook čl. 51 st. 1: six months to bring existing pharmacies into line. -/
def transition : Exception Pharmacy :=
  { source := rulebook "čl. 51 st. 1", holds := fun p => p.inTransition = true }

/-- Rulebook čl. 38 st. 1: "Apoteka je dužna voditi knjige evidencije: prometa opojnih droga, prometa otrova,
laboratorijski dnevnik, knjige evidencije prometa, evidenciju izdavanih lijekova na ponovljiv recept i druge knjige u
skladu sa posebnim propisima o apotekarskoj djelatnosti u skladu sa obimom svog rada."

'U skladu sa obimom svog rada': a record is due where the pharmacy does the work it records. 'U skladu sa posebnim
propisima' is read with 'druge knjige', which it follows; it is no clause by which the named records give way. -/
def pharmacyRecords : Norm Pharmacy Records :=
  { source := rulebook "čl. 38 st. 1, čl. 2 st. 1 and 2"
    enacted := 20120531
    scope := IsApoteka
    exceptions := [transition]
    deontic := .duty fun p r =>
      (p.repeatPrescriptions = true → r.repeatPrescriptions = true) ∧
      (p.narcotics = true → r.narcotics = true) ∧
      (p.poisons = true → r.poisons = true) ∧
      (p.laboratory = true → r.laboratory = true) ∧
      r.traffic = true }

/-- A depot that dispenses finished medicines on repeat prescriptions. -/
def witness : Pharmacy :=
  { form := .depot, repeatPrescriptions := true, narcotics := false, poisons := false, laboratory := false
    inTransition := false }

def consumptionOnly : Records :=
  { consumption := true, repeatPrescriptions := false, narcotics := false, poisons := false, laboratory := false
    traffic := false }

theorem unsettled : ¬ Settled depotRecords pharmacyRecords ∧ ¬ Settled pharmacyRecords depotRecords :=
  unsettled_of_rank_ne (by simp [depotRecords, pharmacyRecords, law, rulebook]) id id

/-- **The conflict.** A depot dispenses on repeat prescriptions and keeps only the record of consumption. The law allows
exactly that (it is a depot); the rulebook, whose 'apoteka' includes depots, requires the record of medicines dispensed
on repeat prescriptions too. The collision is shown on that record alone. -/
theorem conflict : GenuineConflict depotRecords pharmacyRecords :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      ⟨Or.inr (Or.inr (Or.inl rfl)), by simp [pharmacyRecords, transition, witness]⟩,
      consumptionOnly, ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      fun h => absurd (h.1 rfl) (by decide)⟩,
    unsettled⟩

/-- *Lex superior*: the law is the norm to apply in the depot. -/
theorem law_prevails : PrevailsBy .superior depotRecords pharmacyRecords :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: outside depots the law's exception does not apply and nothing collides. -/
theorem no_collision_elsewhere {p : Pharmacy} (h : p.form ≠ .depot) : ¬ Collide depotRecords pharmacyRecords p :=
  fun hc => h hc.1.1

end BihLaw.Findings.Bih1674CrossCheck
