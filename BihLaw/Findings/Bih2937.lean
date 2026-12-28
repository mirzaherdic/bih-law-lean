import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2937: report of a prohibited weapon within two years: no criminal proceedings (SBK Zakon o nabavci, držanju i nošenju oružja i municije čl. 81 st. 4) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-2048, with the answer MH-1985 gave to the shared question (BIH-2776, BIH-2777).

**The cantonal law**: Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (čl. 81 is text of 12/14).
* čl. 81 st. 1: 'Lice koje posjeduje oružje čiji su nabavka, držanje i nošenje zabranjeni prema odredbama ovoga zakona, dužno je to oružje i municiju prijaviti
  nadležnoj policijskoj stanici najkasnije u roku od dvije godine od dana stupanja na snagu ovoga zakona radi predaje ili onesposobljavanja.'
* čl. 81 st. 4: 'Ako lice postupi u skladu sa stavom (1) ovoga člana a prije policijskih istražnih radnji, …, i započinjanju istrage krivičnih djela te
  hitnih istražnih radnji …, odnosno početkom primjene policijskih ovlaštenja …, neće se pokretati prekršajni niti krivični postupak.'
* čl. 8 st. 1 tač. a and st. 2: prohibited are weapons of category A, and some cold weapons carried in public. Automatic firearms were category A in 12/14
  (čl. 7 st. 2 tač. b, read in the gazette) and are since 10/22 (čl. 7 tač. a item 2).
* čl. 2 st. 3 takes out members of the armed forces, the police and other state bodies who hold weapons under the rules of their service.
* čl. 86: in force on the eighth day after publication, applied six months later.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 18 (text of 59/14): 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo,
  osim ako zakonom nije drugačije propisano.' Čl. 17: the proceedings start only at the prosecutor's request. Čl. 231 st. 3: no investigation after
  limitation, amnesty or pardon 'ili ako postoje druge okolnosti koje isključuju krivično gonjenje'.
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje,
  municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 2: one to ten years for a
  larger quantity. St. 3: 'Ko dobrovoljno preda sredstva iz stava 1. ovog člana nadležnom organu, može se blaže kazniti.'
* KZ čl. 122: 'Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …' (st. 1); 'Amnestiju za krivična djela propisana ovim
  i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona.' (st. 2); 'Amnestija se daje
  zakonom.' (st. 3).

**Is a cantonal law a 'zakon' in ZKP čl. 18?** For an offence of the KZ, no (`Reading.parliamentOnly`): KZ čl. 122 leaves freeing persons from prosecution
for it to the Parliament of the Federation, and gives the assembly of a canton only the offences of its own laws. KZ čl. 371 st. 3 agrees: a milder sentence
for the same act presupposes proceedings. An inference: a standing rule for whoever hands a weapon in may be thought no 'amnestija', and then čl. 122 does
not speak of it. The other answer (`Reading.anyLaw`) settles the pair for the canton (`settled_if_any_law`), and nothing collides if the cantonal rule is one
of the circumstances of ZKP čl. 231 st. 3 (`no_conflict_if_excluding_circumstance`).

**Time.** 12/14 is of October 2014, so the two years ended in the autumn of 2016 and nobody can report under st. 1 any more. St. 4 has no end: it still
protects those who reported. Prosecution is time-barred (KZ čl. 15 st. 1) after five years for st. 1 of čl. 371 (tač. e) and after fifteen for a larger quantity,
st. 2 (tač. c), without interruptions (čl. 16): `TimeBarred`. So for one rifle the collision lasted into 2021 (`witness`, `ended_for_one_weapon`), for a larger
quantity it lasts into 2031 (`still_open_for_larger_quantity`).

**Left out.** ZKP čl. 228 st. 1 (officials report offences): a report starts no proceedings. Whether a canton may regulate criminal procedure at all
(competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2937

inductive Weapon where
  /-- A firearm of category A: citizens may not acquire it at all, such as an automatic rifle. -/
  | categoryA
  /-- A cold weapon čl. 8 st. 1 tač. a prohibits; no 'vatreno oružje' of the KZ. -/
  | prohibitedCold
  /-- A firearm of category B, acquired with an approval. -/
  | permit
  deriving Repr, DecidableEq

/-- A person who holds a weapon in the canton. -/
structure HandIn where
  weapon : Weapon
  acquiredUnauthorised : Bool
  heldUnauthorised : Bool
  /-- 'veća količina' (KZ čl. 371 st. 2). -/
  largerQuantity : Bool
  /-- A member of a body of čl. 2 st. 3 who has the weapon under the rules of the service. -/
  serviceMember : Bool
  /-- Reported to the police station for hand-in or deactivation. -/
  reported : Bool
  /-- Within two years of the entry into force of the law. -/
  withinTwoYears : Bool
  /-- Before the investigative acts, the investigation and the police powers čl. 81 st. 4 lists. -/
  beforePolice : Bool
  /-- Whole years between the end of the holding and the prosecutor's decision. -/
  yearsSince : Nat
  /-- Amnesty (by a law of the Federation) or pardon (ZKP čl. 231 st. 3). -/
  pardoned : Bool
  deriving Repr, DecidableEq

/-- What the prosecutor does. -/
inductive Conduct where
  | prosecute
  | refrain
  deriving Repr, DecidableEq

/-- Which laws ZKP čl. 18 yields to, for an offence of the KZ (see the header). -/
inductive Reading where
  /-- KZ čl. 122 st. 2: not a cantonal law. -/
  | parliamentOnly
  /-- Any law, a cantonal one too. -/
  | anyLaw
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article := "čl. 81 st. 4" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm HandIn :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1 and 2: a firearm acquired without authority, or held without authority where citizens may not acquire it at all. -/
def CodeOffence (s : HandIn) : Prop :=
  (s.acquiredUnauthorised = true ∧ s.weapon ≠ .prohibitedCold) ∨ (s.heldUnauthorised = true ∧ s.weapon = .categoryA)

/-- KZ čl. 15 st. 1 tač. e (up to three years of prison: five years) and tač. c (up to ten: fifteen). -/
def TimeBarred (s : HandIn) : Prop := (if s.largerQuantity then 15 else 5) ≤ s.yearsSince

/-- SBK čl. 81 st. 4 with st. 1 (quoted above). -/
def Covered (s : HandIn) : Prop :=
  s.weapon ≠ .permit ∧ s.serviceMember = false ∧ s.reported = true ∧ s.withinTwoYears = true ∧ s.beforePolice = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception HandIn :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => TimeBarred s ∨ s.pardoned = true }

/-- ZKP čl. 18 (quoted above). Conditions: an offence, and evidence of it. It yields to laws; to a cantonal one only on `Reading.anyLaw`. -/
def mustProsecute (r : Reading) : Norm HandIn Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => CodeOffence s ∧ evidence.Holds s
    exceptions := [statutoryBar]
    yields := fun src => src.rank = .law ∧ (r = .anyLaw ∨ ∀ n, src.jurisdiction ≠ .canton n)
    deontic := .duty fun _ c => c = .prosecute }

/-- The cantonal article (quoted above): 'neće se pokretati prekršajni niti krivični postupak'. -/
def noProceedings : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := Covered
    deontic := .duty fun _ c => c = .refrain }

/-- Every case of both articles collides, whatever law ZKP čl. 18 yields to, unless a bar of the federal law stands in the way. -/
theorem collide_of (r : Reading) (s : HandIn) (ho : CodeOffence s) (he : evidence.Holds s) (hb : ¬ statutoryBar.holds s) (hc : Covered s) :
    Collide (mustProsecute r) noProceedings s := by
  refine ⟨⟨⟨ho, he⟩, ?_⟩, Norm.applies_of_no_exceptions rfl hc, ?_⟩
  · intro e hm
    simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at hm
    subst hm
    exact hb
  · intro c h
    have h1 : c = Conduct.prosecute := h.1
    have h2 : c = Conduct.refrain := h.2
    rw [h1] at h2
    exact Conduct.noConfusion h2

theorem unsettled : ¬ Settled (mustProsecute .parliamentOnly) noProceedings ∧ ¬ Settled noProceedings (mustProsecute .parliamentOnly) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h)
    (fun h => h.2.elim (fun h => Reading.noConfusion h) (fun h => h "Srednjobosanski" rfl)) (fun h => h)

/-- In March 2016 a man reports an automatic rifle he has held for years without authority; the police take it over. The prosecutor decides that year. -/
def witness : HandIn :=
  { weapon := .categoryA, acquiredUnauthorised := false, heldUnauthorised := true, largerQuantity := false, serviceMember := false, reported := true,
    withinTwoYears := true, beforePolice := true, yearsSince := 0, pardoned := false }

/-- The rifle of `witness` was held for years: an offence of KZ čl. 371 st. 1, with evidence of it and not time-barred, so ZKP čl. 18 orders the prosecution.
It was reported within the two years and before the police had acted: SBK čl. 81 st. 4 bars the proceedings. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) noProceedings :=
  ⟨witness, collide_of _ _ (Or.inr ⟨rfl, rfl⟩) (h _ (List.mem_singleton.2 rfl)) (by simp [statutoryBar, TimeBarred, witness])
    ⟨fun h => Weapon.noConfusion h, rfl, rfl, rfl, rfl⟩, unsettled⟩

/-- The same man with a larger quantity of automatic rifles, and a prosecutor who decides ten years later, in 2026. -/
def largerWitness : HandIn := { witness with largerQuantity := true, yearsSince := 10 }

/-- For a larger quantity (KZ čl. 371 st. 2) the collision has not ended with time. -/
theorem still_open_for_larger_quantity (h : evidence.Holds largerWitness) :
    GenuineConflictAt (mustProsecute .parliamentOnly) noProceedings largerWitness :=
  ⟨collide_of _ _ (Or.inr ⟨rfl, rfl⟩) h (by simp [statutoryBar, TimeBarred, largerWitness, witness])
    ⟨fun h => Weapon.noConfusion h, rfl, rfl, rfl, rfl⟩, unsettled⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law : Settled noProceedings (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "Srednjobosanski" := fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩, ?_⟩
  intro β hβ
  cases β with
  | specialis => exact order hβ.1
  | posterior => exact order hβ.1
  | superior =>
    rcases hβ.1 with h | h | h
    · exact order h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hβ with h | h
    · exact h
    · exact order h.2.1

/-- ZKP čl. 18 if the cantonal rule were one of the 'druge okolnosti koje isključuju krivično gonjenje' of čl. 231 st. 3. -/
def withCircumstance (r : Reading) : Norm HandIn Conduct :=
  { mustProsecute r with exceptions := { source := procedureSource "čl. 231 st. 3", holds := Covered } :: (mustProsecute r).exceptions }

theorem no_conflict_if_excluding_circumstance (r : Reading) : ¬ GenuineConflict (withCircumstance r) noProceedings :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

/-- For one weapon nothing collides once five years have passed: ZKP čl. 18 no longer orders the prosecution. -/
theorem ended_for_one_weapon (r : Reading) (s : HandIn) (hq : s.largerQuantity = false) (hy : 5 ≤ s.yearsSince) :
    ¬ Collide (mustProsecute r) noProceedings s :=
  not_collide_of_defeated_left ⟨statutoryBar, List.Mem.head _, Or.inl (by simp [TimeBarred, hq, hy])⟩

/-- A report after the two years is outside čl. 81. -/
theorem no_collision_after_two_years (r : Reading) (s : HandIn) (h : s.withinTwoYears = false) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hb : s.withinTwoYears = true := hc.2.1.1.2.2.2.1
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2937
