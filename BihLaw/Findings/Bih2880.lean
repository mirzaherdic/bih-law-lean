import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2880: report of a prohibited weapon: no court proceedings (ŽZH Zakon o oružju i streljivu čl. 90 st. 3) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-2037, with the answer MH-1985 gave to the shared question (BIH-2776, BIH-2777).

**The cantonal law**: Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21, in force 18. 4. 2017.
* čl. 90 st. 1: 'Fizičke i pravne osobe koje posjeduju oružje i streljivo čija je nabava, držanje i nošenje prema odredbama ovog Zakona zabranjeno dužne
  su to oružje i streljivo prijaviti Policijskoj upravi, …, najkasnije u roku od pet godina od dana stupanja na snagu ovog Zakona.'
* čl. 90 st. 2: the police officer takes the weapon over. St. 3: 'Protiv osoba iz stavka (1) ovog članka neće se voditi sudski postupak.'
* čl. 10 tač. a: prohibited are firearms and ammunition of category A (čl. 9 st. 2 tač. b: 'automatsko vatreno oružje'), and some cold weapons.
* čl. 2 takes out members of the armed forces, the police and other state bodies who carry weapons under the rules of their service.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom
  nije drugačije propisano.' Čl. 17: the proceedings are started and conducted only at the prosecutor's request. Čl. 45 st. 1 and st. 2 tač. i: the
  prosecutor prosecutes the offenders and 'podiže i zastupa optužnicu pred sudom'. Čl. 231 st. 3: no investigation after limitation, amnesty or pardon
  'ili ako postoje druge okolnosti koje isključuju krivično gonjenje'.
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje …, ili ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije
  čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 3: 'Ko dobrovoljno preda sredstva iz stava 1. ovog člana
  nadležnom organu, može se blaže kazniti.'
* KZ čl. 122: 'Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …' (st. 1); 'Amnestiju za krivična djela propisana ovim
  i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona.' (st. 2); 'Amnestija se daje
  zakonom.' (st. 3).

**Is a cantonal law a 'zakon' in ZKP čl. 18?** For an offence of the KZ, no (`Yielding.parliamentOnly`): KZ čl. 122 leaves freeing persons from prosecution
for it to the Parliament of the Federation, and gives the assembly of a canton only the offences of its own laws. KZ čl. 371 st. 3 agrees: a milder sentence
for the same act presupposes proceedings. An inference: a standing rule for whoever reports a weapon may be thought no 'amnestija'. The other answer
(`Yielding.anyLaw`) settles the pair for the canton (`settled_if_any_law`), and nothing collides if the cantonal rule is one of the circumstances of ZKP
čl. 231 st. 3 (`no_conflict_if_excluding_circumstance`).

**'Sudski postupak'** (`Court.every`) takes in criminal proceedings: the words are not limited, and for an automatic weapon the proceedings a holder has to
fear are those for KZ čl. 371. Read as misdemeanour proceedings only, nothing collides (`no_conflict_if_misdemeanour_only`). An investigation without an
indictment (`Conduct.investigateOnly`) would respect čl. 90 but is not the prosecution ZKP čl. 18 orders.

**Time.** Reporting under st. 1 ended in April 2022; st. 3 has no end. The offence is time-barred five years after the holding ended (KZ čl. 15 st. 1 tač. e,
čl. 16 st. 1), so for a report of March 2022 not before March 2027 (`barred` is false in `witness`).

**Left out.** ZKP čl. 228 st. 1: a report starts no proceedings. Čl. 89 st. 5 (weapons that may be held). Whether a canton may regulate criminal procedure at
all (competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2880

inductive Weapon where
  /-- A firearm of category A: citizens may not acquire it at all, such as an automatic rifle. -/
  | categoryA
  /-- A cold weapon čl. 10 tač. a prohibits; no 'vatreno oružje' of the KZ. -/
  | prohibitedCold
  /-- A firearm of category B, acquired with an approval. -/
  | permit
  deriving Repr, DecidableEq

/-- A person who possesses a weapon in the canton. -/
structure Holder where
  weapon : Weapon
  acquiredUnauthorised : Bool
  heldUnauthorised : Bool
  /-- A member of a body of čl. 2 who carries the weapon under the rules of the service. -/
  serviceMember : Bool
  /-- Reported to the police administration. -/
  reported : Bool
  /-- Within five years of 18. 4. 2017. -/
  withinFiveYears : Bool
  /-- Limitation, amnesty (by a law of the Federation) or pardon (ZKP čl. 231 st. 3). -/
  barred : Bool
  deriving Repr, DecidableEq

/-- What the prosecutor does. -/
inductive Conduct where
  /-- Investigates and brings the indictment before the court. -/
  | prosecute
  /-- Investigates and stops short of the court. -/
  | investigateOnly
  | refrain
  deriving Repr, DecidableEq

/-- Which laws ZKP čl. 18 yields to, for an offence of the KZ. -/
inductive Yielding where
  /-- KZ čl. 122 st. 2: not a cantonal law. -/
  | parliamentOnly
  /-- Any law, a cantonal one too. -/
  | anyLaw
  deriving Repr, DecidableEq

/-- Which proceedings 'sudski postupak' covers. -/
inductive Court where
  | every
  | misdemeanourOnly
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article := "čl. 90 st. 3" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm Holder :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1: a firearm acquired without authority, or held without authority where citizens may not acquire it at all. -/
def CodeOffence (s : Holder) : Prop :=
  (s.acquiredUnauthorised = true ∧ s.weapon ≠ .prohibitedCold) ∨ (s.heldUnauthorised = true ∧ s.weapon = .categoryA)

/-- ŽZH čl. 90 st. 3 with st. 1 (quoted above): a prohibited weapon, reported in time, by a person čl. 2 does not take out. -/
def Covered (s : Holder) : Prop :=
  s.weapon ≠ .permit ∧ s.serviceMember = false ∧ s.reported = true ∧ s.withinFiveYears = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception Holder :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.barred = true }

/-- ZKP čl. 18 (quoted above). Conditions: an offence, and evidence of it. It yields to laws; to a cantonal one only on `Yielding.anyLaw`. -/
def mustProsecute (y : Yielding) : Norm Holder Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => CodeOffence s ∧ evidence.Holds s
    exceptions := [statutoryBar]
    yields := fun src => src.rank = .law ∧ (y = .anyLaw ∨ ∀ n, src.jurisdiction ≠ .canton n)
    deontic := .duty fun _ c => c = .prosecute }

/-- ŽZH čl. 90 st. 3 (quoted above): 'neće se voditi sudski postupak'. -/
def noCourtProceedings (k : Court) : Norm Holder Conduct :=
  { source := cantonalSource
    scope := Covered
    deontic := .duty fun _ c => k = .every → c ≠ .prosecute }

/-- In March 2022 a man reports an automatic rifle he has held for years without authority; the police take it over. -/
def witness : Holder :=
  { weapon := .categoryA, acquiredUnauthorised := false, heldUnauthorised := true, serviceMember := false, reported := true, withinFiveYears := true,
    barred := false }

theorem federal_applies (y : Yielding) (h : Determined [evidence] witness) : (mustProsecute y).applies witness := by
  refine ⟨⟨Or.inr ⟨rfl, rfl⟩, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact Bool.noConfusion (show false = true from hc)

theorem cantonal_applies (k : Court) : (noCourtProceedings k).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨fun h => Weapon.noConfusion h, rfl, rfl, rfl⟩

/-- The rifle of `witness` was held for years: an offence of KZ čl. 371 st. 1, with evidence of it, so ZKP čl. 18 orders the prosecution. It was reported
in time: the cantonal law bars court proceedings. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) (noCourtProceedings .every) :=
  ⟨witness, ⟨federal_applies _ h, cantonal_applies _, fun _ hc => hc.2 rfl hc.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h)
      (fun h => h.2.elim (fun h => Yielding.noConfusion h) (fun h => h "Zapadnohercegovački" rfl)) (fun h => h)⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law (k : Court) : Settled (noCourtProceedings k) (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "Zapadnohercegovački" := fun h => Jurisdiction.noConfusion h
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
def withCircumstance (y : Yielding) : Norm Holder Conduct :=
  { mustProsecute y with exceptions := { source := procedureSource "čl. 231 st. 3", holds := Covered } :: (mustProsecute y).exceptions }

theorem no_conflict_if_excluding_circumstance (y : Yielding) (k : Court) : ¬ GenuineConflict (withCircumstance y) (noCourtProceedings k) :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

/-- If 'sudski postupak' means misdemeanour proceedings only, prosecuting the offence honours both. -/
theorem no_conflict_if_misdemeanour_only (y : Yielding) : ¬ GenuineConflict (mustProsecute y) (noCourtProceedings .misdemeanourOnly) :=
  fun ⟨_, h, _⟩ => h.2.2 .prosecute ⟨rfl, fun e => Court.noConfusion e⟩

/-- Once the prosecution is time-barred, nothing collides. -/
theorem no_collision_once_barred (y : Yielding) (k : Court) (s : Holder) (h : s.barred = true) :
    ¬ Collide (mustProsecute y) (noCourtProceedings k) s :=
  not_collide_of_defeated_left ⟨statutoryBar, List.Mem.head _, h⟩

end BihLaw.Findings.Bih2880
