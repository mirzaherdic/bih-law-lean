import BihLaw.Defeasible

/-!
# BIH-4555, cross-check (MH-3976)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Pravilnik za prijem radnika u radni odnos u osnovnim i srednjim školama kao javnim
ustanovama na području Kantona Sarajevo (Službene novine Kantona Sarajevo 8/25, 37/25, 16/26), čl. 1–9; Zakon o odgoju i
obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24), čl. 1, 9, 11, 99,
141; Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24), čl. 1–4, 20, 20a, 181, 182.

Not fully blind: `docs/method/conflicts--cantonal-laws.md`, which the method has a session on a cantonal law read, says
that this pair was proved once and that čl. 1 of the Zakon o radu is the open question. The first module and the
finding's explanation were not opened.

## Readings

* *'Bez javnog konkursa'* (law čl. 99 st. 9), *'bez objavljivanja konkursa'* (rulebook čl. 7 st. 1): in both acts the
  konkurs is the public notice itself ('upražnjeno mjesto oglašava se putem javnog konkursa', law čl. 99 st. 6; rulebook
  čl. 5), and neither asks for another notice in its place. So the permission covers a hiring with no public notice.
* *'U skladu sa kolektivnim ugovorom'*: the permission reaches only the cases the collective agreements define. Their
  text for the schools of the Canton is not in the corpus, so that the agreement covers the case is a condition of the
  situation (`slucajIzKolektivnogUgovora`), and the witness assumes one.
* *The founder*: čl. 20a st. 2 binds public institutions founded by the Federation, a canton, a city or a municipality.
  Schools of a church or religious community are outside it, and outside the rulebook (čl. 1 st. 2).
* *Zakon o radu čl. 1*: the law regulates employment 'ako drugim zakonom … nije drugačije određeno'. Čl. 99 st. 9 is a
  provision of a law that determines this very matter otherwise. Whether 'drugi zakon' takes in a canton's law is not
  said. For it: the words name no legislator. Against: čl. 20a st. 2 itself names the public institutions of the
  cantons, st. 4 leaves the cantons only the procedure of that same hiring, and čl. 181 has them bring their rules into
  line with the law. `conflict` takes the clause as not reaching the cantonal law; `settled_if_cantonal_law_counts`
  takes it as reaching it. No words of either law decide between them.
-/

namespace BihLaw.Findings.Bih4555CrossCheck

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Pravilnik za prijem radnika u radni odnos u osnovnim i srednjim školama kao javnim ustanovama na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 8/25, 37/25, 16/26", article }

def zakonKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

def zakonORadu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

inductive Osnivac where
  | federacija
  | kanton
  | grad
  | opcina
  | crkvaIliVjerskaZajednica
  | drugi
  deriving Repr, DecidableEq

/-- Founders named in čl. 20a st. 2. -/
def Osnivac.javni : Osnivac → Bool
  | .federacija | .kanton | .grad | .opcina => true
  | .crkvaIliVjerskaZajednica | .drugi => false

/-- A school in Kanton Sarajevo is about to employ a person. -/
structure Prijem where
  /-- The school is a 'javna ustanova'. -/
  javnaUstanova : Bool
  osnivac : Osnivac
  /-- The person is newly admitted to employment ('prijem u radni odnos'), not redistributed from the list of workers
  whose work is no longer needed (law čl. 99 st. 2, 3). -/
  noviPrijem : Bool
  /-- A collective agreement in force for the activity lets this employment be made without a konkurs. -/
  slucajIzKolektivnogUgovora : Bool

/-- How the school hires. -/
structure Postupak where
  zakljucujeUgovor : Bool
  /-- A public notice of the post was carried out before. -/
  prethodnoJavnoOglasavanje : Bool

/-- Law čl. 99 st. 9: "Izuzetno, radni odnos može se zasnovati ugovorom o radu na određeno ili na neodređeno vrijeme i bez
javnog konkursa u skladu sa kolektivnim ugovorom." -/
def bezKonkursaZakon : Norm Prijem Postupak :=
  { source := zakonKS "čl. 99 st. 9",
    enacted := 20240719,
    scope := fun s => s.javnaUstanova = true ∧ s.osnivac ≠ .crkvaIliVjerskaZajednica ∧
      s.slucajIzKolektivnogUgovora = true,
    deontic := .permission fun _ c => c.zakljucujeUgovor = true }

/-- Rulebook čl. 7 st. 1: "Radni odnos na određeno i neodređeno vrijeme se može zasnovati i bez objavljivanja konkursa na
način i pod uslovima definisanim važećim kolektivnim ugovorima za djelatnosti predškolskog odgoja, osnovnog odgoja i
obrazovanja i za djelatnost srednjeg obrazovanja u Kantonu Sarajevo."; čl. 1 st. 2 leaves out institutions founded by a
church or religious community. -/
def bezKonkursaPravilnik : Norm Prijem Postupak :=
  { bezKonkursaZakon with source := pravilnik "čl. 7 st. 1", enacted := 20250228 }

/-- Zakon o radu čl. 20a st. 2: "… kao i u javnim ustanovama i javnim preduzećima čiji je osnivač Federacija, kanton, grad
ili općina, … prijem u radni odnos vrši se nakon provedene procedure obaveznog javnog oglašavanja za prijem u radni
odnos." Its other employers are no schools. Here čl. 1 is not read as giving way to a cantonal law. -/
def nakonOglasa : Norm Prijem Postupak :=
  { source := zakonORadu "čl. 20a st. 2",
    scope := fun s => s.javnaUstanova = true ∧ s.osnivac.javni = true ∧ s.noviPrijem = true,
    deontic := .duty fun _ c => c.zakljucujeUgovor = true → c.prethodnoJavnoOglasavanje = true }

/-- A primary school founded by the Canton employs a new person, in a case its collective agreement names, without any
notice. -/
def witness : Prijem :=
  { javnaUstanova := true, osnivac := .kanton, noviPrijem := true, slucajIzKolektivnogUgovora := true }

/-- The cantonal law allows the hiring of `witness` with no public notice; the federal law forbids it. Two legal orders,
and the clause of Zakon o radu čl. 1 read as not reaching a cantonal law: nothing settles the pair. -/
theorem conflict : GenuineConflict bezKonkursaZakon nakonOglasa := by
  refine ⟨witness, ⟨⟨by simp [bezKonkursaZakon, witness], by simp [bezKonkursaZakon]⟩,
    ⟨by simp [nakonOglasa, Osnivac.javni, witness], by simp [nakonOglasa]⟩,
    ⟨{ zakljucujeUgovor := true, prethodnoJavnoOglasavanje := false }, rfl, ?_⟩⟩, ?_⟩
  · intro h
    have h' := h rfl
    cases h'
  · exact unsettled_of_order_ne (by simp [bezKonkursaZakon, nakonOglasa, zakonKS, zakonORadu]) (fun h => h) (fun h => h)

/-- The same for the rulebook's own permission. -/
theorem conflict_pravilnik : GenuineConflict bezKonkursaPravilnik nakonOglasa := by
  refine ⟨witness, ⟨⟨by simp [bezKonkursaPravilnik, bezKonkursaZakon, witness],
      by simp [bezKonkursaPravilnik, bezKonkursaZakon]⟩,
    ⟨by simp [nakonOglasa, Osnivac.javni, witness], by simp [nakonOglasa]⟩,
    ⟨{ zakljucujeUgovor := true, prethodnoJavnoOglasavanje := false }, rfl, ?_⟩⟩, ?_⟩
  · intro h
    have h' := h rfl
    cases h'
  · exact unsettled_of_order_ne (by simp [bezKonkursaPravilnik, nakonOglasa, pravilnik, zakonORadu])
      (fun h => h) (fun h => h)

/-- The other reading of Zakon o radu čl. 1 ("… ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno"):
a cantonal law is a 'drugi zakon' too. -/
def nakonOglasaUstupa : Norm Prijem Postupak :=
  { nakonOglasa with yields := fun src => src.act = (zakonKS "").act ∧ src.rank = .law }

/-- Control: on that reading the federal rule gives way to čl. 99 st. 9 and there is no defect. -/
theorem settled_if_cantonal_law_counts : Settled bezKonkursaZakon nakonOglasaUstupa := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  have hord : ¬ SameOrder nakonOglasaUstupa bezKonkursaZakon := by
    simp [SameOrder, nakonOglasaUstupa, nakonOglasa, bezKonkursaZakon, zakonKS, zakonORadu]
  cases β with
  | specialis => exact hord hp.1
  | posterior => exact hord hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hord h.1
    · simp [StateConstitutionOver, nakonOglasaUstupa, nakonOglasa, zakonORadu] at h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- On that reading the case is also outside the federal rule for the rulebook, which only repeats the law. -/
def drugiZakon : Exception Prijem :=
  { source := zakonORadu "čl. 1", holds := bezKonkursaZakon.scope }

theorem no_collision_pravilnik_if_cantonal_law_counts (s : Prijem) :
    ¬ Collide bezKonkursaPravilnik { nakonOglasa with exceptions := [drugiZakon] } s := by
  intro ⟨⟨ha, _⟩, ⟨_, hb⟩, _⟩
  exact hb drugiZakon (by simp) ha

/-- Control: where no collective agreement names the case, nothing collides. -/
theorem no_collision_without_agreement (s : Prijem) (h : s.slucajIzKolektivnogUgovora = false) :
    ¬ Collide bezKonkursaZakon nakonOglasa s := by
  intro ⟨⟨⟨_, _, he⟩, _⟩, _⟩
  rw [h] at he
  cases he

end BihLaw.Findings.Bih4555CrossCheck
