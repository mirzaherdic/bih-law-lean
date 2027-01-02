import BihLaw.Defeasible

/-!
# BIH-0862, cross-check (MH-3693)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Okvirni zakon o osnovnom i srednjem obrazovanju u BiH (18/03), čl. 1, 4, 5,
12, 16, 22–27, 34–39, 57–60; Zakon o osnovnom školstvu of Kanton 10 (12/04, 12/08), čl. 1–5, 20, 42, 44, 58.

**Claim.** Transfer to another school as a disciplinary measure (cantonal čl. 58) against the compulsory attendance of
the school of the catchment area (state čl. 12).

## Readings

* *'Određena škola'* (state čl. 12 st. 2) is the school of the catchment area in which the pupil lives: st. 1 has every
  pupil of compulsory age enrolled there, and st. 3 speaks of 'pohađanja određene škole iz ovog člana'. Were it
  whatever school the authority names, nothing would collide (`no_collision_if_designated_school`).
* *The ways out* are closed: a private school, or an exemption 'kao što je to predviđeno ovim zakonom'. The law provides
  one, st. 3: the ministry, on the parents' request, in exceptional cases, to protect the child's rights.
* *Whom it binds.* Čl. 1 st. 16 obliges the cantonal authorities and the schools to apply the law's norms, so a school
  or ministry may not take the pupil out of that school. If čl. 12 spoke to the pupil alone, the pupil would still be
  ordered to attend two schools (`conflict_for_pupil`).
* *'Neprimjereno ponašanje'* is for the school, on appeal the Ministry, to determine: an open term.
* The measure may name a school of the same catchment area where there are two; the witness has one.
-/

namespace BihLaw.Findings.Bih0862CrossCheck

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

/-- Which school the pupil is to attend after the decision. -/
inductive Skola where
  /-- A school of the catchment area in which the pupil lives. -/
  | upisnoPodrucje
  /-- A school outside that area. -/
  | druga
  deriving DecidableEq, Repr

/-- A pupil of a primary school in Kanton 10 about whom the school, and on appeal the Ministry, decides. -/
structure Ucenik where
  /-- 'u dobi obaveznog pohađanja nastave' (state čl. 12 st. 1, 16 st. 2; cantonal čl. 5 st. 2). -/
  obaveznaDob : Bool
  /-- Attends a private school (state čl. 12 st. 2). -/
  privatna : Bool
  /-- The parents asked for an exemption (state čl. 12 st. 3). -/
  zahtjevRoditelja : Bool
  /-- The ministry found an exceptional case, needed to protect the child's rights and best for the child
  (state čl. 12 st. 3). -/
  iznimanSlucaj : Bool
  /-- The school imposed the measure 'premještaj u drugu školu' (cantonal čl. 58 st. 2). -/
  izrecenPremjestaj : Bool

/-- "Zbog neprimjerenog ponašanja" (cantonal čl. 58 st. 2). -/
def neprimjereno : OpenTerm Ucenik :=
  { term := "neprimjerenog ponašanja", source := k10 "čl. 58 st. 2",
    decidedBy := "škola, a po žalbi Ministarstvo",
    why := "The law lists no acts; the conditions of the measures are left to the school's statute (čl. 58 st. 3)." }

/-- State čl. 12 st. 2, first exception: "osim ako učenik ne pohađa privatnu školu". The 'ne' is pleonastic. -/
def privatnaSkola : Exception Ucenik :=
  { source := okvirni "čl. 12 st. 2", holds := fun s => s.privatna = true }

/-- State čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti
od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da
je to najbolje u interesu djeteta." -/
def izuzece : Exception Ucenik :=
  { source := okvirni "čl. 12 st. 3", holds := fun s => s.zahtjevRoditelja = true ∧ s.iznimanSlucaj = true }

/-- State čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su
nastanjeni."; st. 2: "Pohađanje određene škole je obavezno, osim ako …"; čl. 1 st. 16 binds cantonal authorities and
schools to apply it. -/
def obaveznaSkola : Norm Ucenik Skola :=
  { source := okvirni "čl. 12 st. 1, 2; čl. 1 st. 16",
    scope := fun s => s.obaveznaDob = true,
    exceptions := [privatnaSkola, izuzece],
    deontic := .duty fun _ c => c = .upisnoPodrucje }

/-- Cantonal čl. 58 st. 2: "Zbog neprimjerenog ponašanja učeniku se mogu izricati pedagoško-stegovne mjere: … i premještaj
u drugu školu."; st. 5: "U slučaju kada Ministarstvo potvrdi mjeru premještaja, odredit će školu u koju se učenik
premješta, a ta škola mora primiti učenika."; st. 6: "Odluka Ministarstva po žalbi je konačna." No words limit which
other school it may be. -/
def premjestaj : Norm Ucenik Skola :=
  { source := k10 "čl. 58 st. 2, 5, 6",
    scope := fun s => neprimjereno.Holds s ∧ s.izrecenPremjestaj = true,
    deontic := .permission fun _ c => c = .druga }

def witness : Ucenik :=
  { obaveznaDob := true, privatna := false, zahtjevRoditelja := false, iznimanSlucaj := false,
    izrecenPremjestaj := true }

theorem obavezna_applies : obaveznaSkola.applies witness :=
  ⟨rfl, by simp [obaveznaSkola, privatnaSkola, izuzece, witness]⟩

/-- A pupil of the seventh grade of a public school, twelve years old, is moved for misconduct to a school in another
catchment area. The parents asked for nothing and appealed; the Ministry confirms the measure and names the school. The
canton allows it; the state law keeps the pupil in the school of the area. -/
theorem conflict (h : Determined [neprimjereno] witness) : GenuineConflict premjestaj obaveznaSkola :=
  ⟨witness, ⟨⟨⟨h _ (List.mem_singleton_self _), rfl⟩, by simp [premjestaj]⟩, obavezna_applies,
    .druga, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [premjestaj, obaveznaSkola, k10, okvirni]) (fun h => h) (fun h => h)⟩

/-- The confirmed measure as an order to the pupil to attend the school named. -/
def nalogUceniku : Norm Ucenik Skola :=
  { premjestaj with deontic := .duty fun _ c => c = .druga }

/-- Čl. 12 read as binding only the pupil: two schools are then compulsory at once. -/
theorem conflict_for_pupil (h : Determined [neprimjereno] witness) : GenuineConflict nalogUceniku obaveznaSkola :=
  ⟨witness, ⟨⟨⟨h _ (List.mem_singleton_self _), rfl⟩, by simp [nalogUceniku, premjestaj]⟩, obavezna_applies,
    fun c hc => by have := hc.1.symm.trans hc.2; cases this⟩,
    unsettled_of_order_ne (by simp [nalogUceniku, premjestaj, obaveznaSkola, k10, okvirni]) (fun h => h) (fun h => h)⟩

/-- The reading not taken: 'određena škola' is any school the authority has named. -/
def obaveznaImenovana : Norm Ucenik Skola :=
  { obaveznaSkola with deontic := .duty fun s c => s.izrecenPremjestaj = true ∨ c = .upisnoPodrucje }

theorem no_collision_if_designated_school (s : Ucenik) : ¬ Collide premjestaj obaveznaImenovana s := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn (Or.inl ha.1.2)

/-- A transfer the parents themselves asked for in an exceptional case is no conflict. -/
theorem no_collision_on_exemption (s : Ucenik) (h1 : s.zahtjevRoditelja = true) (h2 : s.iznimanSlucaj = true) :
    ¬ Collide premjestaj obaveznaSkola s :=
  not_collide_of_defeated_right ⟨izuzece, by simp [obaveznaSkola], h1, h2⟩

end BihLaw.Findings.Bih0862CrossCheck
