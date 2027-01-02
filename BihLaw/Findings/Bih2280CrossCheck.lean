import BihLaw.Defeasible

/-!
# BIH-2280, cross-check (MH-2879)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene
novine Federacije BiH 49/06, 51/09), čl. 3–5, 13, 60; Ustav Federacije Bosne i Hercegovine, čl. VI.A, VI.B, VI.C.

## Readings

* *Is the Constitution's city closed?* Čl. VI.A st. 1 has no 'samo'. For a closed description: it says for what area a
  city is formed; st. 4 composes every city council of the same number of councillors 'iz svake općine', 'osim ako nije
  drugačije propisano ovim Ustavom', so only the Constitution departs from that model; it does so for Sarajevo (VI.B)
  and, for a city that is one unit, for Mostar (VI.C). Against: the sentence can be read as saying what happens where
  such municipalities exist, and 'u skladu sa federalnim zakonom' can be read as leaving the conditions to the law.
  `conflict` rests on the first reading, `no_collision_if_not_closed` and `settled_if_left_to_law` are the others.
  No words decide for certain.
* *'Odnosno'* in čl. 5 st. 2 joins two sizes, either of which is enough; the witness of `conflict` meets both.
* *Open terms.* That a municipality is such an urban whole, or of such importance, is for the federal legislature to find.
  The blind version had both as facts of the situation; made `OpenTerm`s after the comparison (`formalizing.md`).
* *Čl. 5 st. 4* lifts the conditions of st. 1 and 2 for a municipality of special historical and cultural importance.
-/

namespace BihLaw.Findings.Bih2280CrossCheck

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- An area for which a federal law on a city is proposed. -/
structure Podrucje where
  brojOpcina : Nat
  /-- The municipalities are 'urbano i teritorijalno povezane svakodnevnim potrebama građana'. -/
  povezane : Bool
  /-- The council of the municipality has decided for the city. -/
  odlukaVijeca : Bool
  stanovnika : Nat
  stanovnikaUSredistu : Nat
  /-- The Constitution itself provides for this city (Sarajevo, VI.B; Mostar, VI.C). -/
  gradPoUstavu : Bool

/-- The criterion of čl. 5 st. 1. -/
def urbanaCjelina : OpenTerm Podrucje :=
  { term := "urbanu, infrastrukturnu cjelinu povezanu svakodnevnim potrebama stanovništva", source := zakon "čl. 5 st. 1",
    decidedBy := "the Parliament of the Federation, which founds the city by law", why := "the law gives no measure for it" }

/-- The condition of čl. 5 st. 4. -/
def posebanZnacaj : OpenTerm Podrucje :=
  { term := "od posebnog historijskog i kulturnog značaja", source := zakon "čl. 5 st. 4",
    decidedBy := "the Parliament of the Federation, which founds the city by law", why := "the law gives no measure for it" }

/-- What the federal legislature does. -/
inductive Postupanje where
  | osnivaGrad
  | neOsniva
  deriving DecidableEq, Repr

/-- Čl. 5 st. 2: "Grad se, osim ustavom, uspostavlja federalnim zakonom na osnovu sporazuma o udruživanju dviju ili više
općina, odnosno odluke općinskog vijeća općine koja ispunjava propisane kriterije stava 1. ovog člana, a koja ima
najmanje 30.000 stanovnika, odnosno u čijem gradskom središtu kao zaokruženom urbanom području živi najmanje 10.000
stanovnika." Its second case, the single municipality. -/
def gradOdJedneOpcine : Norm Podrucje Postupanje :=
  { source := zakon "čl. 5 st. 2", enacted := 20060907,
    scope := fun s => s.brojOpcina = 1 ∧ s.gradPoUstavu = false ∧ urbanaCjelina.Holds s ∧ s.odlukaVijeca = true ∧
      (30000 ≤ s.stanovnika ∨ 10000 ≤ s.stanovnikaUSredistu),
    deontic := .permission fun _ c => c = .osnivaGrad }

/-- Čl. 5 st. 4: "Izuzetno od uvjeta iz st. 1. i 2. ovog člana, gradom se može proglasiti općina od posebnog historijskog
i kulturnog značaja." -/
def gradPoZnacaju : Norm Podrucje Postupanje :=
  { source := zakon "čl. 5 st. 4", enacted := 20060907,
    scope := fun s => s.brojOpcina = 1 ∧ s.gradPoUstavu = false ∧ posebanZnacaj.Holds s,
    deontic := .permission fun _ c => c = .osnivaGrad }

/-- Čl. VI.A st. 1: "Za područje dvije ili više općina koje su urbano i teritorijalno povezane svakodnevnim potrebama
građana, formira se grad kao jedinica lokalne uprave i samouprave, u skladu sa federalnim zakonom.", read with st. 4 as
closed: a law founds a city only for such an area, unless the Constitution provides for the city itself. -/
def gradViseOpcina : Norm Podrucje Postupanje :=
  { source := ustav "čl. VI.A st. 1",
    scope := fun s => s.gradPoUstavu = false,
    deontic := .duty fun s c => c = .osnivaGrad → 2 ≤ s.brojOpcina ∧ s.povezane = true }

/-- One municipality of 40 000 people, 20 000 of them in its centre, whose council has decided for a city. -/
def witness : Podrucje :=
  { brojOpcina := 1, povezane := false, odlukaVijeca := true, stanovnika := 40000,
    stanovnikaUSredistu := 20000, gradPoUstavu := false }

/-- One small municipality. -/
def witnessZnacaj : Podrucje :=
  { witness with stanovnika := 9000, stanovnikaUSredistu := 3000 }

/-- If the legislature finds `witness` to be an urban whole, the law allows it to be made a city; the Constitution, read as closed, has no city of one municipality. The
higher rank of the Constitution decides what applies and does not reconcile the two. -/
theorem conflict (h : Determined [urbanaCjelina] witness) : GenuineConflict gradOdJedneOpcine gradViseOpcina := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, h _ (List.mem_singleton.2 rfl), rfl, Or.inl (by decide)⟩, by simp [gradOdJedneOpcine]⟩,
    ⟨rfl, by simp [gradViseOpcina]⟩, ⟨.osnivaGrad, rfl, ?_⟩⟩,
    unsettled_of_rank_ne (by simp [gradOdJedneOpcine, gradViseOpcina, zakon, ustav]) (fun h => h) (fun h => h)⟩
  intro h
  exact absurd (h rfl).1 (by decide)

/-- The same for the exception of čl. 5 st. 4. -/
theorem conflict_znacaj (h : Determined [posebanZnacaj] witnessZnacaj) : GenuineConflict gradPoZnacaju gradViseOpcina := by
  refine ⟨witnessZnacaj, ⟨⟨⟨rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, by simp [gradPoZnacaju]⟩,
    ⟨rfl, by simp [gradViseOpcina]⟩, ⟨.osnivaGrad, rfl, ?_⟩⟩,
    unsettled_of_rank_ne (by simp [gradPoZnacaju, gradViseOpcina, zakon, ustav]) (fun h => h) (fun h => h)⟩
  intro h
  exact absurd (h rfl).1 (by decide)

/-- Čl. VI.A st. 1 read as a rule only for an area of two or more connected municipalities: there a city is formed. -/
def gradZaViseOpcina : Norm Podrucje Postupanje :=
  { source := ustav "čl. VI.A st. 1",
    scope := fun s => 2 ≤ s.brojOpcina ∧ s.povezane = true,
    deontic := .duty fun _ c => c = .osnivaGrad }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_not_closed (s : Podrucje) :
    ¬ Collide gradOdJedneOpcine gradZaViseOpcina s ∧ ¬ Collide gradPoZnacaju gradZaViseOpcina s := by
  constructor <;>
  · intro ⟨⟨⟨h1, _⟩, _⟩, ⟨⟨h2, _⟩, _⟩, _⟩
    omega

/-- 'U skladu sa federalnim zakonom' read as leaving to the federal law for which areas a city is formed. -/
def gradPremaZakonu : Norm Podrucje Postupanje :=
  { gradViseOpcina with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- Control: on that reading the Constitution makes room for the law and the pair is settled. -/
theorem settled_if_left_to_law : Settled gradOdJedneOpcine gradPremaZakonu := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  have hne : gradPremaZakonu.source.rank ≠ gradOdJedneOpcine.source.rank := by
    simp [gradPremaZakonu, gradViseOpcina, gradOdJedneOpcine, zakon, ustav]
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2280CrossCheck
