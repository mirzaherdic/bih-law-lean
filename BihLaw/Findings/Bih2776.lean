import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2776: voluntary hand-in of a prohibited weapon: no criminal proceedings (TK Zakon o oružju i municiji čl. 80 st. 4) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-1985.

**The cantonal law**: Zakon o oružju i municiji, Službene novine Tuzlanskog kantona 3/25, 10/26.
* čl. 80 st. 1: 'Osoba koja dođe u posjed oružja, bitnih dijelova i municije kategorije A, mora takvo oružje, bitne dijelove i municiju, uz prethodnu
  najavu, dragovoljno predati nadležnoj policijskoj stanici.'
* čl. 80 st. 4: 'Protiv osobe koja dragovoljno preda oružje iz stavka (1) ovog članka, a prije istražnih radnji policije …, započinjanju istrage kaznenih
  djela, te hitnih istražnih radnji …, odnosno početkom primjene policijskih ovlaštenja … neće se pokretati prekršajni niti kazneni postupak.'
* čl. 8 st. 1 bans category A for everyone; st. 2 lets sports shooters have one kind of semi-automatic weapon. The witness has an automatic one.
* čl. 81 st. 2 extends the rule to categories B and C held on 19. 3. 2025. Not encoded: holding those is an offence of the canton's own čl. 73, not of the KZ.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom
  nije drugačije propisano.' Čl. 17: the proceedings start only at the prosecutor's request. Čl. 231 st. 3: no investigation after limitation, amnesty or
  pardon 'ili ako postoje druge okolnosti koje isključuju krivično gonjenje'.
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje,
  municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 3: 'Ko dobrovoljno preda
  sredstva iz stava 1. ovog člana nadležnom organu, može se blaže kazniti.'
* KZ čl. 122: 'Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …' (st. 1); 'Amnestiju za krivična djela propisana ovim
  i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona.' (st. 2); 'Amnestija se daje
  zakonom.' (st. 3).

**The question: is a cantonal law a 'zakon' in ZKP čl. 18?** The word alone does not decide: the ZKP says 'zakonom kantona' or 'kantonalnim zakonom' where it
names one (čl. 2, 24, 46), but its 'zakonom propisana kazna' (čl. 233) also covers cantonal offences. KZ čl. 122 decides it for an offence of the KZ: freeing
persons from prosecution for it is for the Parliament of the Federation, by law; the assembly of a canton may do so for the offences of its own laws. So
the duty yields to a law, but for an offence of the KZ not to a cantonal one (`Reading.parliamentOnly`). KZ čl. 371 st. 3 agrees: for the same act
it gives a milder sentence, which presupposes proceedings.

This is an inference: a standing rule for whoever hands a weapon in may be thought no 'amnestija', and then čl. 122 would not speak of it. The other
reading (`Reading.anyLaw`) is proved as a control: the pair is settled for the canton (`settled_if_any_law`), and nothing collides if the cantonal rule is
one of the circumstances of ZKP čl. 231 st. 3 (`no_conflict_if_excluding_circumstance`).

**Left out.** ZKP čl. 228 st. 1 (officials report offences): a report starts no proceedings, so it can be made although the cantonal law bars them.
The misdemeanour proceedings. Whether a canton may regulate criminal procedure at all (competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2776

/-- The weapon, by what the law allows citizens. -/
inductive Weapon where
  /-- Category A: a firearm citizens may not acquire at all ('čija nabavka građanima uopće nije dozvoljena'), such as an automatic rifle. -/
  | prohibited
  /-- Category B: a firearm that may be acquired with an approval. -/
  | permit
  deriving Repr, DecidableEq

/-- A person who comes to the police with a firearm. -/
structure HandIn where
  weapon : Weapon
  /-- Acquired without authority. -/
  acquiredUnauthorised : Bool
  /-- Held without authority. -/
  heldUnauthorised : Bool
  /-- Handed in voluntarily ('dragovoljno preda'). -/
  handedIn : Bool
  /-- 'uz prethodnu najavu'. -/
  announced : Bool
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article := "čl. 80 st. 4" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm HandIn :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1: a firearm acquired without authority, or held without authority where citizens may not acquire it at all. -/
def CodeOffence (s : HandIn) : Prop :=
  s.acquiredUnauthorised = true ∨ (s.heldUnauthorised = true ∧ s.weapon = .prohibited)

/-- The conditions of the cantonal article (quoted above). -/
def Covered (s : HandIn) : Prop := s.weapon = .prohibited ∧ s.handedIn = true ∧ s.announced = true ∧ s.beforePolice = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception HandIn :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- ZKP čl. 18 (quoted above). Conditions: an offence, and evidence of it. It yields to laws; to a cantonal one only on `Reading.anyLaw`. -/
def mustProsecute (r : Reading) : Norm HandIn Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => CodeOffence s ∧ evidence.Holds s
    exceptions := [statutoryBar]
    yields := fun src => src.rank = .law ∧ (r = .anyLaw ∨ ∀ n, src.jurisdiction ≠ .canton n)
    deontic := .duty fun _ c => c = .prosecute }

/-- The cantonal article (quoted above): 'neće se pokretati'. -/
def noProceedings : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := Covered
    deontic := .duty fun _ c => c = .refrain }

/-- A man who has kept an automatic rifle at home for years without authority announces it and hands it in before the police have done anything. -/
def witness : HandIn :=
  { weapon := .prohibited, acquiredUnauthorised := false, heldUnauthorised := true, handedIn := true, announced := true, beforePolice := true,
    otherBar := false }

theorem federal_applies (r : Reading) (h : Determined [evidence] witness) : (mustProsecute r).applies witness := by
  refine ⟨⟨Or.inr ⟨rfl, rfl⟩, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩
  intro e he
  simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hc
  exact Bool.noConfusion (show false = true from hc)

theorem cantonal_applies : noProceedings.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem collide (r : Reading) (h : Determined [evidence] witness) : Collide (mustProsecute r) noProceedings witness := by
  refine ⟨federal_applies r h, cantonal_applies, ?_⟩
  intro c hc
  have h1 : c = Conduct.prosecute := hc.1
  have h2 : c = Conduct.refrain := hc.2
  rw [h1] at h2
  exact Conduct.noConfusion h2

/-- The weapon of `witness` is prohibited and was held for years: an offence of KZ čl. 371 st. 1, with evidence of it, so ZKP čl. 18 orders the prosecution.
It was handed in before the police had acted: the cantonal law bars the proceedings. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) noProceedings :=
  ⟨witness, collide .parliamentOnly h,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h)
      (fun h => h.2.elim (fun h => Reading.noConfusion h) (fun h => h "Tuzlanski" rfl)) (fun h => h)⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law : Settled noProceedings (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "Tuzlanski" := fun h => Jurisdiction.noConfusion h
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

/-- Where the police acted first, the cantonal law bars nothing. -/
theorem no_collision_after_police (r : Reading) (s : HandIn) (h : s.beforePolice = false) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hb : s.beforePolice = true := hc.2.1.1.2.2.2
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2776
