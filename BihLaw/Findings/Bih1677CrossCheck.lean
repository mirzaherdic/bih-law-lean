import BihLaw.Defeasible

/-!
# BIH-1677, cross-check (MH-1504)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

Zakon o apotekarskoj djelatnosti čl. 11 st. 1: any natural person may found a pharmacy institution, 'u svim oblicima
svojine'. Rulebook 41/12 čl. 3 with čl. 21: a professional entitled to prescribe medical devices may not be owner or
co-owner of a pharmacy that retails medical devices.
-/

namespace BihLaw.Findings.Bih1677CrossCheck

inductive Founder where
  | municipality
  | canton
  /-- 'domaće i strano fizičko … lice' -/
  | naturalPerson
  /-- 'domaće i strano … pravno lice' -/
  | legalPerson
  deriving DecidableEq

inductive Outlet where
  /-- 'apoteka zdravstvena ustanova' (law čl. 5 st. 2 tač. a) -/
  | pharmacyInstitution
  /-- 'apoteka u privatnoj praksi', only for a magistar farmacije (law čl. 20) -/
  | privatePracticePharmacy
  /-- 'specijalizirana trgovina za promet na malo medicinskim sredstvima' -/
  | specialisedShop
  deriving DecidableEq

/-- A person about to found an outlet in the Federation. -/
structure Case where
  founder : Founder
  outlet : Outlet
  /-- 'stručno lice koje ima pravo propisivanja medicinskih sredstava' (rulebook čl. 3) -/
  prescribesDevices : Bool
  /-- the outlet retails medical devices ('koje se bave prometom medicinskih sredstava na malo', čl. 21) -/
  retailsDevices : Bool

/-- What the person does. -/
inductive Conduct where
  /-- founds the outlet with own means and so is its owner or co-owner -/
  | foundsAndOwns
  | abstains
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o apotekarskoj djelatnosti"
    gazette := "Službene novine Federacije BiH 40/10", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim sredstvima na malo"
    gazette := "Službene novine Federacije BiH 41/12", article }

/-- Law čl. 11 st. 1: "Apoteku zdravstvenu ustanovu može osnovati općina, kanton, domaće i strano fizičko, odnosno
pravno lice u svim oblicima svojine." The four founders are the whole type, so the outlet is the only condition. The
article excludes no profession. The conditions of čl. 12 (staff, space, equipment, stocks, safety, waste, geographic and
demographic criteria) are about the pharmacy, not about who owns it, and are taken as met. -/
def mayFound : Norm Case Conduct :=
  { source := law "čl. 11 st. 1"
    enacted := 20100722
    scope := fun s => s.outlet = .pharmacyInstitution
    deontic := .permission fun _ c => c = .foundsAndOwns }

/-- The outlets the ban reaches: the specialised shop (čl. 3) and, by čl. 21, "apoteke koje se bave prometom medicinskih
sredstava na malo". -/
def Reached (s : Case) : Prop :=
  s.outlet = .specialisedShop ∨
    ((s.outlet = .pharmacyInstitution ∨ s.outlet = .privatePracticePharmacy) ∧ s.retailsDevices = true)

/-- Rulebook čl. 3: "Stručno lice koje ima pravo propisivanja medicinskih sredstava ne može biti vlasnik ili suvlasnik
specijalizirane trgovine za promet na malo medicinskim sredstvima". Čl. 21: "Odredbe ovog pravilnika u dijelu općih
odredbi, kao i odredbe koje uređuju uvjete prostora, opreme, kadra i vođenje evidencija shodno se primjenjuju i na
apoteke koje se bave prometom medicinskih sredstava na malo." Čl. 3 stands in part 'I - OPĆE ODREDBE', and nothing in
the nature of a pharmacy makes a rule on its owner inapplicable. Čl. 18 st. 1 names 'osnivač odnosno vlasnik'. -/
def prescriberBan : Norm Case Conduct :=
  { source := rulebook "čl. 3, čl. 21"
    enacted := 20120524
    scope := fun s => s.founder = .naturalPerson ∧ s.prescribesDevices = true ∧ Reached s
    deontic := .duty fun _ c => c ≠ .foundsAndOwns }

/-- A doctor who prescribes medical devices founds a pharmacy institution that also sells them. -/
def witness : Case :=
  { founder := .naturalPerson, outlet := .pharmacyInstitution, prescribesDevices := true, retailsDevices := true }

theorem unsettled : ¬ Settled mayFound prescriberBan ∧ ¬ Settled prescriberBan mayFound :=
  unsettled_of_rank_ne (by simp [mayFound, prescriberBan, law, rulebook]) id id

/-- **The conflict.** A doctor entitled to prescribe medical devices founds, and so owns, a pharmacy institution that
retails medical devices. The law lets any natural person do so; the rulebook forbids it to this one. -/
theorem conflict : GenuineConflict mayFound prescriberBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr ⟨Or.inl rfl, rfl⟩⟩,
      Conduct.foundsAndOwns, rfl, fun h => h rfl⟩,
    unsettled⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior mayFound prescriberBan :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: a pharmacy that does not retail medical devices is outside čl. 21, and nothing collides. -/
theorem no_collision_without_devices {s : Case} (h : s.retailsDevices = false) :
    ¬ Collide mayFound prescriberBan s := by
  intro hc
  have ho : s.outlet = .pharmacyInstitution := hc.1.1
  rcases hc.2.1.1.2.2 with h' | ⟨_, h'⟩
  · rw [ho] at h'; cases h'
  · rw [h] at h'; cases h'

end BihLaw.Findings.Bih1677CrossCheck
