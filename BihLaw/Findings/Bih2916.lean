import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2916: amnesty for a weapon reported by 1 January 2025: no criminal proceedings (BPK Закон о набављању, држању и ношењу оружја и муниције čl. 84 st. 2) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-2043, on the shape of BIH-2777.

**The cantonal law** ("BPK"): Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23; čl. 84 is of 16/23, headed 'Amnestija'.
* čl. 84 st. 1: 'Osoba koja posjeduje ili pronađe oružje, bitne dijelove oružja, municiju i minsko-eksplozivna sredstava čije je nabavljanje, držanje i nošenje ovim
  Zakonom zabranjeno ili je za isto potrebno odobrenje za nabavku, obvezno je isto bez odgađanja prijaviti najbližoj policijskoj stanici radi njegove predaje.'
* čl. 84 st. 2: 'Osoba koja najkasnije do 1. 1. 2025. godine postupi sukladno stavku (1) ovog članka, a prije poduzimanja policijskih istražnih radnji ili prije
  započinjanja istrage krivičnog djela ili primjene drugih policijskih ovlaštenja, protiv te osobe se neće pokretati prekršajni niti krivični postupak.'
* čl. 5 tač. б) item 21: '“Амнестија лица” је ослобађање од одговорности за нелегално посједовање оружја, муниције и минско-експлозивних средстава, приликом добровољне
  предаје истог'.
* čl. 6 tač. а item 3, čl. 7 st. 2: automatic firearms are category A and prohibited. Čl. 73 st. 1 tač. а: acquiring, holding or carrying one, or parts for one, is
  an offence of the cantonal law too. Čl. 74 st. 1 tač. а: for category B it is only a misdemeanour.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom
  nije drugačije propisano.' Čl. 231 st. 3: no investigation after limitation, or where the act is 'obuhvaćeno amnestijom ili pomilovanjem', 'ili ako postoje druge
  okolnosti koje isključuju krivično gonjenje'.
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje,
  municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 3: 'Ko dobrovoljno preda
  sredstva iz stava 1. ovog člana nadležnom organu, može se blaže kazniti.'
* KZ čl. 122: 'Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …' (st. 1); 'Amnestiju za krivična djela propisana ovim
  i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona.' (st. 2); 'Amnestija se daje
  zakonom.' (st. 3).

**The question: is a cantonal law a 'zakon' in ZKP čl. 18?** As in BIH-2776 and BIH-2777, KZ čl. 122 st. 2 answers it for an offence of the KZ: only the Parliament of the
Federation frees from prosecution for it (`Reading.parliamentOnly`). Here the main objection to that inference, that a standing rule for whoever hands a weapon in is
no 'amnestija', is weaker: the cantonal law calls čl. 84 an amnesty, defines the word, and set it a last day. The other reading (`Reading.anyLaw`) is
proved as a control: the pair is then settled for the canton (`settled_if_any_law`); and nothing collides if the cantonal rule is one of the circumstances of ZKP
čl. 231 st. 3 (`no_conflict_if_excluding_circumstance`).

**One act, two offences?** For an automatic rifle both BPK čl. 73 and KZ čl. 371 are met. The assembly may free from prosecution for the first; the duty to prosecute the
second stays. For parts of a category A weapon, which the KZ does not name, the offence is the canton's own and nothing collides (`no_collision_for_own_offence`).

**'Bez odgađanja'.** St. 2 protects who acts 'sukladno stavku (1)', which asks for a report without delay. Whether someone who had kept a weapon for years could still
do that is not needed: the witness reports the day after he bought it.

**Time.** The last day limits the report, not the protection: a report made by 1. 1. 2025 still bars proceedings today. Limitation is five years (KZ čl. 15 st. 1 tač. e),
counted from the end of the unlawful state (čl. 16 st. 1), so such a case can still be prosecuted; it is part of `otherBar`.

**Left out.** ZKP čl. 228 st. 1 (officials report offences): a report starts no proceedings. The misdemeanour proceedings. Whether a canton may regulate
criminal procedure at all (competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2916

/-- The weapon, by what the law allows citizens. -/
inductive Weapon where
  /-- Category A: a firearm citizens may not acquire at all ('čija nabavka građanima uopće nije dozvoljena'), such as an automatic rifle. -/
  | prohibited
  /-- Category B: a firearm that may be acquired with an approval. -/
  | permit
  /-- A part of a category A firearm: BPK čl. 73 names it, the KZ does not. -/
  | prohibitedPart
  deriving Repr, DecidableEq

/-- A person who comes to the police with a firearm or a part of one. -/
structure HandIn where
  weapon : Weapon
  /-- Acquired without authority. -/
  acquiredUnauthorised : Bool
  /-- Held without authority. -/
  heldUnauthorised : Bool
  /-- Reported to the nearest police station, for hand-in (čl. 84 st. 1). -/
  reported : Bool
  /-- Reported 'bez odgađanja' (čl. 84 st. 1). -/
  withoutDelay : Bool
  /-- Reported by 1. 1. 2025 (čl. 84 st. 2). -/
  inTerm : Bool
  /-- Before the investigative acts, the investigation and the police powers the cantonal article lists. -/
  beforePolice : Bool
  /-- Limitation, amnesty or pardon (ZKP čl. 231 st. 3). -/
  otherBar : Bool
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

def codeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 84 st. 2" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm HandIn :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1: a firearm acquired without authority, or held without authority where citizens may not acquire it at all. -/
def CodeOffence (s : HandIn) : Prop :=
  (s.acquiredUnauthorised = true ∧ s.weapon ≠ .prohibitedPart) ∨ (s.heldUnauthorised = true ∧ s.weapon = .prohibited)

/-- BPK čl. 73 st. 1 tač. а: a category A firearm, or a part for one, acquired or held. -/
def CantonalOffence (s : HandIn) : Prop := (s.acquiredUnauthorised = true ∨ s.heldUnauthorised = true) ∧ s.weapon ≠ .permit

/-- The conditions of BPK čl. 84 st. 1 and 2 (quoted above). -/
def Covered (s : HandIn) : Prop :=
  s.heldUnauthorised = true ∧ (s.reported = true ∧ s.withoutDelay = true) ∧ s.inTerm = true ∧ s.beforePolice = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception HandIn :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- KZ čl. 122 st. 2: for the offences of its own laws the assembly of the canton may free from prosecution, and čl. 84 st. 2 does. -/
def ownOffence : Exception HandIn :=
  { source := codeSource "čl. 122 st. 2", holds := fun s => ¬ CodeOffence s ∧ Covered s }

/-- ZKP čl. 18 (quoted above). Conditions: an offence, and evidence of it. It yields to laws; to a cantonal one only on `Reading.anyLaw`. -/
def mustProsecute (r : Reading) : Norm HandIn Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => (CodeOffence s ∨ CantonalOffence s) ∧ evidence.Holds s
    exceptions := [statutoryBar, ownOffence]
    yields := fun src => src.rank = .law ∧ (r = .anyLaw ∨ ∀ n, src.jurisdiction ≠ .canton n)
    deontic := .duty fun _ c => c = .prosecute }

/-- The cantonal article (quoted above): 'neće se pokretati'. -/
def noProceedings : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := Covered
    deontic := .duty fun _ c => c = .refrain }

/-- In December 2024 a man buys an automatic rifle without authority and reports it to the nearest police station the next day, before the police have acted. -/
def witness : HandIn :=
  { weapon := .prohibited, acquiredUnauthorised := true, heldUnauthorised := true, reported := true, withoutDelay := true, inTerm := true,
    beforePolice := true, otherBar := false }

theorem federal_applies (r : Reading) (h : Determined [evidence] witness) : (mustProsecute r).applies witness := by
  refine ⟨⟨Or.inl (Or.inr ⟨rfl, rfl⟩), h _ (List.mem_singleton.2 rfl)⟩, ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro hc; exact Bool.noConfusion (show false = true from hc)
  · intro hc; exact hc.1 (Or.inr ⟨rfl, rfl⟩)

theorem cantonal_applies : noProceedings.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, rfl, rfl⟩

theorem collide (r : Reading) (h : Determined [evidence] witness) : Collide (mustProsecute r) noProceedings witness := by
  refine ⟨federal_applies r h, cantonal_applies, ?_⟩
  intro c hc
  have h1 : c = Conduct.prosecute := hc.1
  have h2 : c = Conduct.refrain := hc.2
  rw [h1] at h2
  exact Conduct.noConfusion h2

/-- The weapon of `witness` is prohibited: an offence of KZ čl. 371 st. 1, with evidence of it, so ZKP čl. 18 orders the prosecution. It was reported at once, in
December 2024 and before the police had acted: the cantonal law bars the proceedings. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) noProceedings :=
  ⟨witness, collide .parliamentOnly h,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h)
      (fun h => h.2.elim (fun h => Reading.noConfusion h) (fun h => h "Bosansko-podrinjski" rfl)) (fun h => h)⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law : Settled noProceedings (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "Bosansko-podrinjski" := fun h => Jurisdiction.noConfusion h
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

/-- For a part of a category A weapon the offence is the canton's own, and so is the amnesty: nothing collides. -/
theorem no_collision_for_own_offence (r : Reading) (s : HandIn) (hw : s.weapon = .prohibitedPart) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  refine hc.1.2 ownOffence (List.Mem.tail _ (List.Mem.head _)) ⟨?_, hc.2.1.1⟩
  rintro (h | h)
  · exact h.2 hw
  · rw [hw] at h; exact Weapon.noConfusion h.2

/-- A category B weapon held without a document but not acquired without authority is no offence of either law (BPK čl. 74: a misdemeanour). -/
theorem no_collision_for_misdemeanour (r : Reading) (s : HandIn) (hq : s.acquiredUnauthorised = false) (hw : s.weapon = .permit) :
    ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  rcases hc.1.1.1 with (h | h) | h
  · rw [hq] at h; exact Bool.noConfusion h.1
  · rw [hw] at h; exact Weapon.noConfusion h.2
  · exact h.2 hw

/-- After the last day, or where the police acted first, the cantonal law bars nothing. -/
theorem no_collision_outside_the_amnesty (r : Reading) (s : HandIn) (h : s.inTerm = false ∨ s.beforePolice = false) :
    ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hs : Covered s := hc.2.1.1
  rcases h with h | h
  · exact Bool.noConfusion (h.symm.trans hs.2.2.1)
  · exact Bool.noConfusion (h.symm.trans hs.2.2.2)

end BihLaw.Findings.Bih2916
